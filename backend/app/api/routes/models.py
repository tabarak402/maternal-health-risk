from fastapi import APIRouter

from app.api.deps import DbSession
from app.repositories.model_versions import ModelVersionRepository
from app.schemas.model import ModelInfo

router = APIRouter(prefix="/models", tags=["models"])


def _info(row) -> ModelInfo:
    return ModelInfo(
        name=row.name,
        display_name=row.display_name,
        version=row.version,
        trained_at=row.trained_at,
        is_active=row.is_active,
        test_metrics=row.metrics.get("test", {}),
        cv_metrics=row.metrics.get("cv", {}),
    )


@router.get("", response_model=list[ModelInfo], summary="All trained models and their metrics")
def list_models(db: DbSession):
    return [_info(r) for r in ModelVersionRepository(db).all()]
