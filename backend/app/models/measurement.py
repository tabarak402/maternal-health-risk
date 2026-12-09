from __future__ import annotations

from datetime import datetime

from sqlalchemy import DateTime, Float, ForeignKey, Integer, String, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base


class Measurement(Base):
    """Raw vital signs as the user entered them, stored in canonical units."""

    __tablename__ = "measurements"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), index=True)
    systolic_bp: Mapped[int] = mapped_column(Integer)
    diastolic_bp: Mapped[int] = mapped_column(Integer)
    blood_sugar_mmol: Mapped[float] = mapped_column(Float)
    body_temp_c: Mapped[float] = mapped_column(Float)
    heart_rate: Mapped[int] = mapped_column(Integer)
    age_at_measurement: Mapped[int] = mapped_column(Integer)
    source: Mapped[str] = mapped_column(String(20), default="manual")
    measured_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), index=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())

    user: Mapped[User] = relationship(back_populates="measurements")  # noqa: F821
    predictions: Mapped[list[Prediction]] = relationship(  # noqa: F821
        back_populates="measurement",
        cascade="all, delete-orphan",
        passive_deletes=True,
        order_by="Prediction.id",
    )

    @property
    def latest_prediction(self):
        return self.predictions[-1] if self.predictions else None
