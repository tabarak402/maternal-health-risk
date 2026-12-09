from fastapi import APIRouter
from sqlalchemy import text

from app.api.deps import DbSession
from app.core.config import get_settings

router = APIRouter(tags=["health"])


@router.get("/health")
def health(db: DbSession):
    db.execute(text("SELECT 1"))
    return {"status": "ok", "active_model": get_settings().active_model}
