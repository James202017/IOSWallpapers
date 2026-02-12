from sqlalchemy import String, DateTime, Boolean, Text, func, ForeignKey
from sqlalchemy.orm import Mapped, mapped_column
import uuid
from app.core.db import Base


class GenerationJob(Base):
    __tablename__ = 'generation_jobs'

    id: Mapped[str] = mapped_column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id: Mapped[str] = mapped_column(String, ForeignKey('users.id'), index=True)
    prompt: Mapped[str] = mapped_column(Text)
    style: Mapped[str] = mapped_column(String, default='default')
    status: Mapped[str] = mapped_column(String, default='queued')
    is_live: Mapped[bool] = mapped_column(Boolean, default=False)
    image_url: Mapped[str | None] = mapped_column(String, nullable=True)
    preview_url: Mapped[str | None] = mapped_column(String, nullable=True)
    live_assets_url: Mapped[str | None] = mapped_column(String, nullable=True)
    consumed: Mapped[bool] = mapped_column(Boolean, default=False)
    created_at: Mapped[str] = mapped_column(DateTime(timezone=True), server_default=func.now())
    finished_at: Mapped[str | None] = mapped_column(DateTime(timezone=True), nullable=True)
