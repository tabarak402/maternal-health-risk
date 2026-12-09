from __future__ import annotations

from datetime import datetime

from sqlalchemy import JSON, DateTime, Float, ForeignKey, Integer, String, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base


class Prediction(Base):
    """One model's output for one measurement. Kept separate so a measurement
    can be re-scored by a newer model version without losing history."""

    __tablename__ = "predictions"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    measurement_id: Mapped[int] = mapped_column(ForeignKey("measurements.id", ondelete="CASCADE"), index=True)
    model_version_id: Mapped[int] = mapped_column(ForeignKey("model_versions.id"))
    risk_level: Mapped[str] = mapped_column(String(10))
    prob_low: Mapped[float] = mapped_column(Float)
    prob_mid: Mapped[float] = mapped_column(Float)
    prob_high: Mapped[float] = mapped_column(Float)
    explanation: Mapped[list | None] = mapped_column(JSON, nullable=True)
    alerts: Mapped[list] = mapped_column(JSON, default=list)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())

    measurement: Mapped[Measurement] = relationship(back_populates="predictions")  # noqa: F821
    model_version: Mapped[ModelVersion] = relationship()  # noqa: F821
