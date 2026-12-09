from fastapi import APIRouter

from app.schemas.measurement import PredictionOut, QuickPredictIn
from app.services.risk import quick_predict

router = APIRouter(tags=["predict"])


@router.post(
    "/predict", response_model=PredictionOut, summary="Anonymous one-off prediction (nothing is stored)"
)
def predict(data: QuickPredictIn):
    return quick_predict(data)
