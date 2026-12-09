from datetime import date

from app.services.clinical import (
    age_on,
    c_to_f,
    clinical_alerts,
    f_to_c,
    mgdl_to_mmol,
    pregnancy_week,
)


def test_conversions():
    assert c_to_f(37.0) == 98.6
    assert round(f_to_c(98.6), 1) == 37.0
    assert mgdl_to_mmol(90) == 5.0


def test_age_and_week():
    assert age_on(date(1996, 6, 15), date(2026, 6, 14)) == 29
    assert age_on(date(1996, 6, 15), date(2026, 6, 15)) == 30
    assert pregnancy_week(date(2026, 1, 1), date(2026, 3, 1)) == 8
    assert pregnancy_week(None, date(2026, 3, 1)) is None


def _codes(**kw):
    base = dict(
        systolic=115,
        diastolic=75,
        sugar_mmol=6.0,
        temp_c=36.8,
        heart_rate=75,
        risk_level="low",
        previous_risk=None,
    )
    base.update(kw)
    return {a["code"] for a in clinical_alerts(**base)}


def test_alert_rules():
    assert _codes() == set()
    assert _codes(systolic=145) == {"hypertension"}
    assert _codes(diastolic=112) == {"severe_hypertension"}
    assert _codes(temp_c=38.2) == {"fever"}
    assert _codes(heart_rate=130) == {"tachycardia"}
    assert _codes(risk_level="high") == {"high_risk"}
    assert _codes(risk_level="high", previous_risk="high") == {"repeated_high_risk"}
