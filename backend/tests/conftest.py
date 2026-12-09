import os
import tempfile
from datetime import date, timedelta
from pathlib import Path

import pytest

_tmp = Path(tempfile.mkdtemp()) / "test.db"
os.environ.setdefault("DATABASE_URL", f"sqlite:///{_tmp}")  # CI overrides with PostgreSQL
os.environ["JWT_SECRET"] = "test-secret-key-for-pytest-only"

from fastapi.testclient import TestClient  # noqa: E402

from app.db.base import Base  # noqa: E402
from app.db.session import engine  # noqa: E402
from app.main import app  # noqa: E402

API = "/api/v1"


@pytest.fixture(scope="session")
def client():
    Base.metadata.create_all(engine)
    with TestClient(app) as c:
        yield c


@pytest.fixture(autouse=True)
def _clean_tables():
    yield
    with engine.begin() as conn:
        for table in ("predictions", "measurements", "users"):
            conn.exec_driver_sql(f"DELETE FROM {table}")


def user_payload(email="ayse@example.com", **overrides):
    today = date.today()
    data = {
        "full_name": "Ayşe Yılmaz",
        "email": email,
        "password": "s3cure-pass",
        "birth_date": today.replace(year=today.year - 28).isoformat(),
        "pregnancy_start": (today - timedelta(weeks=20)).isoformat(),
    }
    data.update(overrides)
    return data


@pytest.fixture
def auth_headers(client):
    client.post(f"{API}/auth/register", json=user_payload())
    r = client.post(f"{API}/auth/login", json={"email": "ayse@example.com", "password": "s3cure-pass"})
    return {"Authorization": f"Bearer {r.json()['access_token']}"}


HEALTHY = {"systolic_bp": 110, "diastolic_bp": 70, "blood_sugar": 6.5, "body_temp": 36.8, "heart_rate": 72}
DANGEROUS = {
    "systolic_bp": 160,
    "diastolic_bp": 105,
    "blood_sugar": 15.0,
    "body_temp": 38.9,
    "heart_rate": 95,
}
