"""Create a demo account with two months of realistic measurements.

python -m app.scripts.seed_demo            # demo@example.com / demo1234
"""

from __future__ import annotations

import random
from datetime import UTC, date, datetime, timedelta

from app.core.security import hash_password
from app.db.session import SessionLocal
from app.models import User
from app.repositories.users import UserRepository
from app.schemas.measurement import MeasurementIn
from app.services.models import sync_model_versions
from app.services.risk import RiskService

EMAIL = "demo@example.com"
PASSWORD = "demo1234"


def main() -> None:
    rng = random.Random(7)
    today = date.today()
    with SessionLocal() as db:
        sync_model_versions(db)
        repo = UserRepository(db)
        existing = repo.get_by_email(EMAIL)
        if existing:
            db.delete(existing)
            db.commit()
        user = repo.add(
            User(
                full_name="Elif Kaya",
                email=EMAIL,
                password_hash=hash_password(PASSWORD),
                birth_date=today.replace(year=today.year - 31),
                pregnancy_start=today - timedelta(weeks=27),
            )
        )
        service = RiskService(db)
        now = datetime.now(UTC).replace(minute=0, second=0, microsecond=0)
        days = 60
        for i in range(0, days, 2):
            t = i / days  # blood pressure slowly creeps up in the third trimester
            systolic = int(108 + 32 * t**2 + rng.gauss(0, 4))
            diastolic = int(70 + 20 * t**2 + rng.gauss(0, 3))
            data = MeasurementIn(
                systolic_bp=systolic,
                diastolic_bp=min(diastolic, systolic - 20),
                blood_sugar=round(6.8 + 1.2 * t**3 + rng.gauss(0, 0.2), 1),
                body_temp=round(36.7 + rng.gauss(0, 0.2), 1),
                heart_rate=int(74 + 8 * t + rng.gauss(0, 3)),
                measured_at=now - timedelta(days=days - i, hours=rng.randint(0, 4)),
            )
            service.assess_and_store(user, data)
        print(f"Seeded {EMAIL} / {PASSWORD} with {days // 2} measurements")


if __name__ == "__main__":
    main()
