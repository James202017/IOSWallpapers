from datetime import datetime, timezone
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.db import get_db
from app.api.deps import get_current_user_id
from app.models.generation_job import GenerationJob
from app.schemas.generation import CreateJobRequest

router = APIRouter(prefix='/generation', tags=['generation'])


@router.post('/jobs')
def create_job(payload: CreateJobRequest, user_id: str = Depends(get_current_user_id), db: Session = Depends(get_db)):
    job = GenerationJob(
        user_id=user_id,
        prompt=payload.prompt,
        style=payload.style,
        status='queued',
        is_live=payload.isLive,
    )
    db.add(job)
    db.commit()
    db.refresh(job)
    return {'jobId': job.id, 'status': job.status}


@router.get('/jobs/{job_id}')
def get_job(job_id: str, user_id: str = Depends(get_current_user_id), db: Session = Depends(get_db)):
    job = db.get(GenerationJob, job_id)
    if not job or job.user_id != user_id:
        return {'error': 'not_found'}
    return {
        'jobId': job.id,
        'status': job.status,
        'imageUrl': job.image_url,
        'previewUrl': job.preview_url,
        'livePhotoZipUrl': job.live_assets_url,
    }


@router.post('/jobs/{job_id}/mock-complete')
def mock_complete(job_id: str, user_id: str = Depends(get_current_user_id), db: Session = Depends(get_db)):
    job = db.get(GenerationJob, job_id)
    if not job or job.user_id != user_id:
        return {'error': 'not_found'}
    job.status = 'succeeded'
    job.image_url = f'https://cdn.example.com/{job.id}.jpg'
    job.preview_url = f'https://cdn.example.com/{job.id}_preview.jpg'
    if job.is_live:
        job.live_assets_url = f'https://cdn.example.com/{job.id}_live.zip'
    job.finished_at = datetime.now(timezone.utc)
    db.commit()
    return {'ok': True}
