from typing import Annotated

from fastapi import APIRouter, File, Query, Response, UploadFile, status

from app.api.deps import CurrentUser, DbSession
from app.repositories.measurements import MeasurementRepository
from app.schemas.measurement import (
    ImportResult,
    MeasurementIn,
    MeasurementOut,
    MeasurementPage,
    StatsOut,
)
from app.services.errors import DomainError
from app.services.importer import import_measurements
from app.services.risk import RiskService, to_measurement_out
from app.services.stats import build_stats

router = APIRouter(prefix="/measurements", tags=["measurements"])

MAX_UPLOAD_BYTES = 2 * 1024 * 1024


@router.post(
    "",
    response_model=MeasurementOut,
    status_code=status.HTTP_201_CREATED,
    summary="Record vital signs and get an explained risk assessment",
)
def create(data: MeasurementIn, user: CurrentUser, db: DbSession):
    return to_measurement_out(RiskService(db).assess_and_store(user, data))


@router.get("", response_model=MeasurementPage)
def list_measurements(
    user: CurrentUser,
    db: DbSession,
    limit: Annotated[int, Query(ge=1, le=100)] = 20,
    offset: Annotated[int, Query(ge=0)] = 0,
):
    rows, total = MeasurementRepository(db).list_for_user(user.id, limit, offset)
    return MeasurementPage(
        items=[to_measurement_out(m) for m in rows], total=total, limit=limit, offset=offset
    )


@router.get("/stats", response_model=StatsOut)
def stats(user: CurrentUser, db: DbSession, days: Annotated[int, Query(ge=1, le=365)] = 90):
    return build_stats(db, user, days)


@router.post("/import", response_model=ImportResult, summary="Import measurements from a .csv or .xlsx file")
async def import_file(user: CurrentUser, db: DbSession, file: Annotated[UploadFile, File()]):
    content = await file.read(MAX_UPLOAD_BYTES + 1)
    if len(content) > MAX_UPLOAD_BYTES:
        raise DomainError("File is larger than 2 MB")
    return import_measurements(db, user, file.filename or "", content)


@router.get("/{measurement_id}", response_model=MeasurementOut)
def get_one(measurement_id: int, user: CurrentUser, db: DbSession):
    return to_measurement_out(RiskService(db).get(user, measurement_id))


@router.delete("/{measurement_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete(measurement_id: int, user: CurrentUser, db: DbSession):
    RiskService(db).delete(user, measurement_id)
    return Response(status_code=status.HTTP_204_NO_CONTENT)
