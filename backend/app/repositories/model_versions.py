from sqlalchemy import select, update
from sqlalchemy.orm import Session

from app.models import ModelVersion


class ModelVersionRepository:
    def __init__(self, db: Session) -> None:
        self.db = db

    def all(self) -> list[ModelVersion]:
        return list(self.db.scalars(select(ModelVersion).order_by(ModelVersion.name)).all())

    def get(self, name: str, version: str) -> ModelVersion | None:
        return self.db.scalar(
            select(ModelVersion).where(ModelVersion.name == name, ModelVersion.version == version)
        )

    def upsert(
        self, *, name: str, display_name: str, version: str, metrics: dict, trained_at: str
    ) -> ModelVersion:
        row = self.get(name, version)
        if row is None:
            row = ModelVersion(name=name, version=version)
            self.db.add(row)
        row.display_name = display_name
        row.metrics = metrics
        row.trained_at = trained_at
        self.db.commit()
        return row

    def set_active(self, name: str) -> None:
        self.db.execute(update(ModelVersion).values(is_active=(ModelVersion.name == name)))
        self.db.commit()
