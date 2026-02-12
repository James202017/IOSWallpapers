from datetime import datetime, timedelta, timezone
from fastapi import APIRouter, Depends
from pydantic import BaseModel
from sqlalchemy.orm import Session
from sqlalchemy import select

from app.core.db import get_db
from app.api.deps import get_current_user_id
from app.models.subscription import Subscription
from app.models.quota import Quota

router = APIRouter(prefix='/iap', tags=['iap'])


class VerifyRequest(BaseModel):
    signedTransactionInfo: str
    signedRenewalInfo: str | None = None


@router.post('/verify')
def verify_iap(payload: VerifyRequest, user_id: str = Depends(get_current_user_id), db: Session = Depends(get_db)):
    # MVP mock: считаем, что транзакция валидна.
    # TODO: подключить Apple App Store Server API + JWS verify.
    sub = db.execute(select(Subscription).where(Subscription.user_id == user_id).order_by(Subscription.updated_at.desc())).scalars().first()

    if not sub:
        sub = Subscription(
            user_id=user_id,
            product_id='wallpaperai.monthly',
            status='active',
            original_transaction_id='mock_tx',
            expires_at=datetime.now(timezone.utc) + timedelta(days=30)
        )
        db.add(sub)
    else:
        sub.status = 'active'
        sub.expires_at = datetime.now(timezone.utc) + timedelta(days=30)

    quota = db.get(Quota, user_id)
    if not quota:
        quota = Quota(user_id=user_id, free_total=5, free_used=0, daily_used=0)
        db.add(quota)

    if quota.premium_mode is None:
        quota.premium_mode = 'immediate'
    if quota.premium_mode == 'immediate' and (quota.premium_remaining is None or quota.premium_remaining <= 0):
        quota.premium_remaining = 20

    db.commit()
    return {
        'isPremium': True,
        'expiresAt': sub.expires_at,
        'productId': sub.product_id,
    }
