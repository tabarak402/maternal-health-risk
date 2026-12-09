"""Core use case: turn a set of vital signs into a stored, explained risk assessment."""

from __future__ import annotations

from datetime import UTC, datetime

import numpy as np
from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.models import Measurement, Prediction, User
from app.repositories.measurements import MeasurementRepository
from app.schemas.measurement import (
    Contribution,
    MeasurementIn,
    MeasurementOut,
    ModelRef,
    PredictionOut,
    Probabilities,
    QuickPredictIn,
    VitalsIn,
)

from .clinical import age_on, c_to_f, clinical_alerts
from .errors import DomainError, NotFoundError
from .models import active_model_version, registry

LABELS = ["low", "mid", "high"]
FEATURE_KEYS = ["age", "systolic_bp", "diastolic_bp", "blood_sugar", "body_temp", "heart_rate"]


def feature_vector(age: int, v: VitalsIn) -> np.ndarray:
    """Order and units must match the training data: BS in mmol/L, BodyTemp in °F."""
    return np.array(
        [[age, v.systolic_bp, v.diastolic_bp, v.sugar_mmol, c_to_f(v.temp_c), v.heart_rate]],
        dtype=np.float32,
    )


def _display_values(age: int, v: VitalsIn) -> list[float]:
    return [age, v.systolic_bp, v.diastolic_bp, round(v.sugar_mmol, 2), round(v.temp_c, 1), v.heart_rate]


def score(age: int, v: VitalsIn) -> tuple[str, np.ndarray, list[dict] | None, str]:
    settings = get_settings()
    model = registry().get(settings.active_model)
    x = feature_vector(age, v)
    proba = model.predict_proba(x)[0]
    idx = int(np.argmax(proba))
    explanation = None
    if settings.explain_predictions:
        shap_vals = registry().explain(settings.active_model, x[0], idx)
        explanation = [
            {"feature": k, "value": float(val), "contribution": round(c, 4)}
            for k, val, c in zip(FEATURE_KEYS, _display_values(age, v), shap_vals, strict=True)
        ]
        explanation.sort(key=lambda e: abs(e["contribution"]), reverse=True)
    return LABELS[idx], proba, explanation, model.metadata["version"]


def to_prediction_out(p: Prediction) -> PredictionOut:
    return PredictionOut(
        risk_level=p.risk_level,
        probabilities=Probabilities(low=p.prob_low, mid=p.prob_mid, high=p.prob_high),
        explanation=[Contribution(**e) for e in p.explanation] if p.explanation else None,
        alerts=p.alerts,
        model=ModelRef(name=p.model_version.name, version=p.model_version.version),
        created_at=p.created_at,
    )


def to_measurement_out(m: Measurement) -> MeasurementOut:
    p = m.latest_prediction
    return MeasurementOut(
        id=m.id,
        measured_at=m.measured_at,
        systolic_bp=m.systolic_bp,
        diastolic_bp=m.diastolic_bp,
        blood_sugar_mmol=round(m.blood_sugar_mmol, 2),
        body_temp_c=round(m.body_temp_c, 1),
        heart_rate=m.heart_rate,
        age_at_measurement=m.age_at_measurement,
        source=m.source,
        prediction=to_prediction_out(p) if p else None,
    )


class RiskService:
    def __init__(self, db: Session) -> None:
        self.db = db
        self.measurements = MeasurementRepository(db)

    def assess_and_store(self, user: User, data: MeasurementIn, source: str = "manual") -> Measurement:
        measured_at = data.measured_at or datetime.now(UTC)
        if measured_at.tzinfo is None:
            measured_at = measured_at.replace(tzinfo=UTC)
        age = age_on(user.birth_date, measured_at.date())
        if not 12 <= age <= 60:
            raise DomainError("Age at measurement must be between 12 and 60")

        risk, proba, explanation, _ = score(age, data)
        previous = self.measurements.latest_before(user.id, measured_at)
        prev_risk = previous.latest_prediction.risk_level if previous and previous.latest_prediction else None
        alerts = clinical_alerts(
            systolic=data.systolic_bp,
            diastolic=data.diastolic_bp,
            sugar_mmol=data.sugar_mmol,
            temp_c=data.temp_c,
            heart_rate=data.heart_rate,
            risk_level=risk,
            previous_risk=prev_risk,
        )
        measurement = Measurement(
            user_id=user.id,
            systolic_bp=data.systolic_bp,
            diastolic_bp=data.diastolic_bp,
            blood_sugar_mmol=data.sugar_mmol,
            body_temp_c=data.temp_c,
            heart_rate=data.heart_rate,
            age_at_measurement=age,
            source=source,
            measured_at=measured_at,
        )
        prediction = Prediction(
            model_version_id=active_model_version(self.db).id,
            risk_level=risk,
            prob_low=float(proba[0]),
            prob_mid=float(proba[1]),
            prob_high=float(proba[2]),
            explanation=explanation,
            alerts=alerts,
        )
        return self.measurements.add(measurement, prediction)

    def get(self, user: User, measurement_id: int) -> Measurement:
        m = self.measurements.get_for_user(user.id, measurement_id)
        if m is None:
            raise NotFoundError("Measurement not found")
        return m

    def delete(self, user: User, measurement_id: int) -> None:
        self.measurements.delete(self.get(user, measurement_id))


def quick_predict(data: QuickPredictIn) -> PredictionOut:
    risk, proba, explanation, version = score(data.age, data)
    alerts = clinical_alerts(
        systolic=data.systolic_bp,
        diastolic=data.diastolic_bp,
        sugar_mmol=data.sugar_mmol,
        temp_c=data.temp_c,
        heart_rate=data.heart_rate,
        risk_level=risk,
        previous_risk=None,
    )
    return PredictionOut(
        risk_level=risk,
        probabilities=Probabilities(low=float(proba[0]), mid=float(proba[1]), high=float(proba[2])),
        explanation=[Contribution(**e) for e in explanation] if explanation else None,
        alerts=alerts,
        model=ModelRef(name=get_settings().active_model, version=version),
    )
