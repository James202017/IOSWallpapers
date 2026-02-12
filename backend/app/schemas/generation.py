from pydantic import BaseModel


class CreateJobRequest(BaseModel):
    prompt: str
    style: str = 'default'
    aspectRatio: str = '9:16'
    isLive: bool = False
