from datetime import UTC, datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, model_validator

from app.services.clinical import mgdl_to_mmol

FeatureKey = Literal["age", "systolic_bp", "diastolic_bp", "blood_sugar", "body_temp", "heart_rate"]


class VitalsIn(BaseModel):
    systolic_bp: int = Field(ge=70, le=200, description="mmHg")
    diastolic_bp: int = Field(ge=40, le=130, description="mmHg")
    blood_sugar: float = Field(gt=0, description="in `blood_sugar_unit`")
    blood_sugar_unit: Literal["mmol/L", "mg/dL"] = "mmol/L"
    body_temp: float = Field(gt=0, description="in `body_temp_unit`")
    body_temp_unit: Literal["C", "F"] = "C"
    heart_rate: int = Field(ge=40, le=180, description="beats per minute")

    @model_validator(mode="after")
    def _check(self):
        if self.diastolic_bp >= self.systolic_bp:
            raise ValueError("diastolic_bp must be lower than systolic_bp")
        if not 3.0 <= self.sugar_mmol <= 25.0:
            raise ValueError("blood sugar must be between 3 and 25 mmol/L (54-450 mg/dL)")
        if not 35.0 <= self.temp_c <= 41.5:
            raise ValueError("body temperature must be between 35 and 41.5 °C")
        return self

    @property
    def sugar_mmol(self) -> float:
        if self.blood_sugar_unit == "mg/dL":
            return mgdl_to_mmol(self.blood_sugar)
        return self.blood_sugar

    @property
    def temp_c(self) -> float:
        if self.body_temp_unit == "F":
            return (self.body_temp - 32) * 5 / 9
        return self.body_temp


class MeasurementIn(VitalsIn):
    measured_at: datetime | None = None

    @model_validator(mode="after")
    def _not_future(self):
        if self.measured_at is not None:
            ts = self.measured_at
            if ts.tzinfo is None:
                ts = ts.replace(tzinfo=UTC)
            if ts > datetime.now(UTC):
                raise ValueError("measured_at cannot be in the future")
        return self


class QuickPredictIn(VitalsIn):
    age: int = Field(ge=12, le=60)


class Contribution(BaseModel):
    feature: FeatureKey
    value: float
    contribution: float


class AlertOut(BaseModel):
    code: str
    severity: Literal["info", "warning", "critical"]


class Probabilities(BaseModel):
    low: float
    mid: float
    high: float


class ModelRef(BaseModel):
    name: str
    version: str


class PredictionOut(BaseModel):
    risk_level: Literal["low", "mid", "high"]
    probabilities: Probabilities
    explanation: list[Contribution] | None
    alerts: list[AlertOut]
    model: ModelRef
    created_at: datetime | None = None


class MeasurementOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    measured_at: datetime
    systolic_bp: int
    diastolic_bp: int
    blood_sugar_mmol: float
    body_temp_c: float
    heart_rate: int
    age_at_measurement: int
    source: str
    prediction: PredictionOut | None


class MeasurementPage(BaseModel):
    items: list[MeasurementOut]
    total: int
    limit: int
    offset: int


class StatsPoint(BaseModel):
    measured_at: datetime
    systolic_bp: int
    diastolic_bp: int
    blood_sugar_mmol: float
    body_temp_c: float
    heart_rate: int
    risk_level: str | None
    prob_high: float | None


class StatsOut(BaseModel):
    days: int
    count: int
    by_risk: dict[str, int]
    latest_risk: str | None
    points: list[StatsPoint]


class ImportResult(BaseModel):
    imported: int
    errors: list[str]
