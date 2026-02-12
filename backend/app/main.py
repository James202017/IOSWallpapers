from fastapi import FastAPI
from app.core.config import settings
from app.core.db import Base, engine
from app.api.quota import router as quota_router
from app.api.generation import router as generation_router
from app.api.iap import router as iap_router

Base.metadata.create_all(bind=engine)

app = FastAPI(title=settings.APP_NAME)

app.include_router(quota_router)
app.include_router(generation_router)
app.include_router(iap_router)


@app.get('/health')
def health():
    return {'ok': True}
