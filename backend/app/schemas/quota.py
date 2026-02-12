from pydantic import BaseModel
from typing import Optional


class QuotaResponse(BaseModel):
    isPremium: bool
    mode: Optional[str]
    freeLeft: int
    premiumLeft: Optional[int]
    dailyUsed: int
    dailyLimit: int = 5
    canGenerate: bool
    message: str


class ModeRequest(BaseModel):
    mode: str  # immediate | daily


class ConsumeRequest(BaseModel):
    jobId: str
