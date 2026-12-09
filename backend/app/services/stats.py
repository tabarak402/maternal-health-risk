from datetime import UTC, datetime, timedelta

from sqlalchemy.orm import Session

from app.models import User
from app.repositories.measurements import MeasurementRepository
from app.schemas.measurement import StatsOut, StatsPoint


def build_stats(db: Session, user: User, days: int) -> StatsOut:
    since = datetime.now(UTC) - timedelta(days=days)
    rows = MeasurementRepository(db).since(user.id, since)
    by_risk = {"low": 0, "mid": 0, "high": 0}
    points = []
    for m in rows:
        p = m.latest_prediction
        if p:
            by_risk[p.risk_level] += 1
        points.append(
            StatsPoint(
                measured_at=m.measured_at,
                systolic_bp=m.systolic_bp,
                diastolic_bp=m.diastolic_bp,
                blood_sugar_mmol=round(m.blood_sugar_mmol, 2),
                body_temp_c=round(m.body_temp_c, 1),
                heart_rate=m.heart_rate,
                risk_level=p.risk_level if p else None,
                prob_high=round(p.prob_high, 4) if p else None,
            )
        )
    latest = points[-1].risk_level if points else None
    return StatsOut(days=days, count=len(points), by_risk=by_risk, latest_risk=latest, points=points)
