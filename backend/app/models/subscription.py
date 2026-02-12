from sqlalchemy import String, DateTime, func, ForeignKey
from sqlalchemy.orm import Mapped, mapped_column
import uuid
from app.core.db import Base


class Subscription(Base):
    __tablename__ = 'subscriptions'

    id: Mapped[str] = mapped_column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id: Mapped[str] = mapped_column(String, ForeignKey('users.id'), index=True)
    product_id: Mapped[str] = mapped_column(String)
    status: Mapped[str] = mapped_column(String, default='active')
    original_transaction_id: Mapped[str] = mapped_column(String, index=True)
    expires_at: Mapped[str] = mapped_column(DateTime(timezone=True), nullable=True)
    updated_at: Mapped[str] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())
