"""Unit conversions and rule-based clinical alerts.

The model only sees six numbers. These rules add guard rails that do not depend
on the model, based on widely used thresholds (e.g. ACOG: blood pressure
>= 140/90 mmHg in pregnancy is hypertensive; >= 160/110 is severe). They are
informational and never replace a clinician.
"""

from __future__ import annotations

from dataclasses import asdict, dataclass
from datetime import date

MGDL_PER_MMOL = 18.0


def mgdl_to_mmol(value: float) -> float:
    return value / MGDL_PER_MMOL


def c_to_f(value: float) -> float:
    return value * 9 / 5 + 32


def f_to_c(value: float) -> float:
    return (value - 32) * 5 / 9


def age_on(birth: date, on: date) -> int:
    return on.year - birth.year - ((on.month, on.day) < (birth.month, birth.day))


def pregnancy_week(start: date | None, on: date) -> int | None:
    if start is None:
        return None
    days = (on - start).days
    return days // 7 if 0 <= days <= 45 * 7 else None


@dataclass(frozen=True)
class Alert:
    code: str
    severity: str  # "info" | "warning" | "critical"

    def as_dict(self) -> dict:
        return asdict(self)


def clinical_alerts(
    *,
    systolic: int,
    diastolic: int,
    sugar_mmol: float,
    temp_c: float,
    heart_rate: int,
    risk_level: str,
    previous_risk: str | None,
) -> list[dict]:
    alerts: list[Alert] = []
    if systolic >= 160 or diastolic >= 110:
        alerts.append(Alert("severe_hypertension", "critical"))
    elif systolic >= 140 or diastolic >= 90:
        alerts.append(Alert("hypertension", "warning"))
    if temp_c >= 38.0:
        alerts.append(Alert("fever", "warning"))
    if heart_rate > 120:
        alerts.append(Alert("tachycardia", "warning"))
    elif heart_rate < 50:
        alerts.append(Alert("bradycardia", "warning"))
    if sugar_mmol >= 11.1:
        alerts.append(Alert("high_blood_sugar", "warning"))
    if risk_level == "high":
        if previous_risk == "high":
            alerts.append(Alert("repeated_high_risk", "critical"))
        else:
            alerts.append(Alert("high_risk", "warning"))
    return [a.as_dict() for a in alerts]
