"""Keeps the model_versions table in sync with the artifacts on disk."""

from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.ml.registry import ModelRegistry
from app.models import ModelVersion
from app.repositories.model_versions import ModelVersionRepository


def registry() -> ModelRegistry:
    return ModelRegistry.instance(get_settings().model_dir)


def sync_model_versions(db: Session) -> None:
    repo = ModelVersionRepository(db)
    for name, meta in registry().available().items():
        repo.upsert(
            name=name,
            display_name=meta["display_name"],
            version=meta["version"],
            metrics={"test": meta["test_metrics"], "cv": meta["cv_metrics"]},
            trained_at=meta["trained_at"],
        )
    repo.set_active(get_settings().active_model)


def active_model_version(db: Session) -> ModelVersion:
    settings = get_settings()
    meta = registry().available().get(settings.active_model)
    if meta is None:
        raise RuntimeError(f"Active model '{settings.active_model}' not found in {settings.model_dir}")
    repo = ModelVersionRepository(db)
    row = repo.get(settings.active_model, meta["version"])
    if row is None:
        sync_model_versions(db)
        row = repo.get(settings.active_model, meta["version"])
    return row
