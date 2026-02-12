from sqlalchemy import String, Integer, DateTime, func, ForeignKey
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.core.db import Base


class Quota(Base):
    __tablename__ = 'quotas'

    user_id: Mapped[str] = mapped_column(String, ForeignKey('users.id'), primary_key=True)

    free_total: Mapped[int] = mapped_column(Integer, default=5)
    free_used: Mapped[int] = mapped_column(Integer, default=0)

    premium_mode: Mapped[str | None] = mapped_column(String, nullable=True)  # immediate | daily
    premium_remaining: Mapped[int | None] = mapped_column(Integer, nullable=True)
    premium_cycle_started_at: Mapped[str | None] = mapped_column(DateTime(timezone=True), nullable=True)

    daily_used: Mapped[int] = mapped_column(Integer, default=0)
    daily_reset_at: Mapped[str | None] = mapped_column(DateTime(timezone=True), nullable=True)

    mode_changed_at: Mapped[str | None] = mapped_column(DateTime(timezone=True), nullable=True)
    updated_at: Mapped[str] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())

    user = relationship('User', back_populates='quota')
