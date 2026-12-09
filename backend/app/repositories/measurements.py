from datetime import datetime

from sqlalchemy import func, select
from sqlalchemy.orm import Session, selectinload

from app.models import Measurement, Prediction


class MeasurementRepository:
    def __init__(self, db: Session) -> None:
        self.db = db

    def _base(self, user_id: int):
        return (
            select(Measurement)
            .where(Measurement.user_id == user_id)
            .options(selectinload(Measurement.predictions).selectinload(Prediction.model_version))
        )

    def get_for_user(self, user_id: int, measurement_id: int) -> Measurement | None:
        return self.db.scalar(self._base(user_id).where(Measurement.id == measurement_id))

    def list_for_user(self, user_id: int, limit: int, offset: int) -> tuple[list[Measurement], int]:
        total = self.db.scalar(
            select(func.count()).select_from(Measurement).where(Measurement.user_id == user_id)
        )
        rows = self.db.scalars(
            self._base(user_id)
            .order_by(Measurement.measured_at.desc(), Measurement.id.desc())
            .limit(limit)
            .offset(offset)
        ).all()
        return list(rows), int(total or 0)

    def since(self, user_id: int, since: datetime) -> list[Measurement]:
        return list(
            self.db.scalars(
                self._base(user_id)
                .where(Measurement.measured_at >= since)
                .order_by(Measurement.measured_at.asc(), Measurement.id.asc())
            ).all()
        )

    def latest_before(self, user_id: int, before: datetime) -> Measurement | None:
        return self.db.scalar(
            self._base(user_id)
            .where(Measurement.measured_at < before)
            .order_by(Measurement.measured_at.desc(), Measurement.id.desc())
            .limit(1)
        )

    def add(self, measurement: Measurement, prediction: Prediction) -> Measurement:
        measurement.predictions.append(prediction)
        self.db.add(measurement)
        self.db.commit()
        return self.get_for_user(measurement.user_id, measurement.id)

    def delete(self, measurement: Measurement) -> None:
        self.db.delete(measurement)
        self.db.commit()
