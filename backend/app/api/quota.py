from datetime import datetime, timezone
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import select

from app.core.db import get_db
from app.api.deps import get_current_user_id
from app.models.quota import Quota
from app.models.subscription import Subscription
from app.schemas.quota import QuotaResponse, ModeRequest, ConsumeRequest
from app.services.quota_logic import can_generate, consume
from app.models.generation_job import GenerationJob

router = APIRouter(prefix='/quota', tags=['quota'])


def _is_premium(db: Session, user_id: str) -> bool:
    sub = db.execute(
        select(Subscription).where(Subscription.user_id == user_id).order_by(Subscription.updated_at.desc())
    ).scalars().first()
    return bool(sub and sub.status == 'active')


def _get_or_create_quota(db: Session, user_id: str) -> Quota:
    quota = db.get(Quota, user_id)
    if quota:
        return quota
    quota = Quota(user_id=user_id, free_total=5, free_used=0, premium_mode=None, premium_remaining=None, daily_used=0)
    db.add(quota)
    db.commit()
    db.refresh(quota)
    return quota


@router.get('', response_model=QuotaResponse)
def get_quota(user_id: str = Depends(get_current_user_id), db: Session = Depends(get_db)):
    quota = _get_or_create_quota(db, user_id)
    premium = _is_premium(db, user_id)
    ok, msg = can_generate(quota, premium, datetime.now(timezone.utc))
    db.commit()
    return QuotaResponse(
        isPremium=premium,
        mode=quota.premium_mode,
        freeLeft=max(0, quota.free_total - quota.free_used),
        premiumLeft=quota.premium_remaining,
        dailyUsed=quota.daily_used,
        canGenerate=ok,
        message=msg,
    )


@router.post('/mode', response_model=QuotaResponse)
def set_mode(payload: ModeRequest, user_id: str = Depends(get_current_user_id), db: Session = Depends(get_db)):
    if payload.mode not in {'immediate', 'daily'}:
        raise HTTPException(status_code=400, detail='mode must be immediate or daily')

    premium = _is_premium(db, user_id)
    if not premium:
        raise HTTPException(status_code=403, detail='Premium required')

    quota = _get_or_create_quota(db, user_id)
    quota.premium_mode = payload.mode
    if payload.mode == 'immediate' and (quota.premium_remaining is None or quota.premium_remaining <= 0):
        quota.premium_remaining = 20
    db.commit()
    ok, msg = can_generate(quota, premium, datetime.now(timezone.utc))

    return QuotaResponse(
        isPremium=premium,
        mode=quota.premium_mode,
        freeLeft=max(0, quota.free_total - quota.free_used),
        premiumLeft=quota.premium_remaining,
        dailyUsed=quota.daily_used,
        canGenerate=ok,
        message=msg,
    )


@router.post('/consume')
def consume_generation(payload: ConsumeRequest, user_id: str = Depends(get_current_user_id), db: Session = Depends(get_db)):
    premium = _is_premium(db, user_id)

    # lock quota row
    quota = db.execute(select(Quota).where(Quota.user_id == user_id).with_for_update()).scalars().first()
    if not quota:
        quota = _get_or_create_quota(db, user_id)

    job = db.get(GenerationJob, payload.jobId)
    if not job or job.user_id != user_id:
        raise HTTPException(status_code=404, detail='Job not found')
    if job.status != 'succeeded':
        raise HTTPException(status_code=400, detail='Job is not succeeded')
    if job.consumed:
        return {'ok': True, 'alreadyConsumed': True}

    try:
        consume(quota, premium, datetime.now(timezone.utc))
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

    job.consumed = True
    db.commit()
    return {'ok': True, 'remaining': quota.premium_remaining if premium else max(0, quota.free_total - quota.free_used)}
