from typing import Annotated, Literal

from fastapi import APIRouter, Query, Response

from app.api.deps import CurrentUser, DbSession
from app.services.report import build_pdf

router = APIRouter(prefix="/reports", tags=["reports"])


@router.get(
    "/pdf",
    response_class=Response,
    responses={200: {"content": {"application/pdf": {}}}},
    summary="PDF summary of recent measurements",
)
def pdf(
    user: CurrentUser,
    db: DbSession,
    days: Annotated[int, Query(ge=1, le=365)] = 30,
    lang: Literal["en", "tr"] = "en",
):
    content = build_pdf(db, user, days, lang)
    filename = f"pregnancy-risk-report-{days}d.pdf"
    return Response(
        content,
        media_type="application/pdf",
        headers={"Content-Disposition": f'attachment; filename="{filename}"'},
    )
