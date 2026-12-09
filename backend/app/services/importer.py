"""Bulk import of measurements from CSV or Excel (kept from last year's app)."""

from __future__ import annotations

import io

import pandas as pd
from pydantic import ValidationError
from sqlalchemy.orm import Session

from app.models import User
from app.schemas.measurement import ImportResult, MeasurementIn

from .errors import DomainError
from .risk import RiskService

REQUIRED = ["systolic_bp", "diastolic_bp", "blood_sugar", "body_temp", "heart_rate"]
MAX_ROWS = 500


def read_table(filename: str, content: bytes) -> pd.DataFrame:
    name = filename.lower()
    try:
        if name.endswith(".csv"):
            df = pd.read_csv(io.BytesIO(content), encoding="utf-8-sig")
        elif name.endswith((".xlsx", ".xls")):
            df = pd.read_excel(io.BytesIO(content))
        else:
            raise DomainError("Only .csv and .xlsx files are supported")
    except DomainError:
        raise
    except Exception as exc:  # pandas raises many parser-specific errors
        raise DomainError(f"Could not read file: {exc}") from exc
    df.columns = [str(c).strip().lower() for c in df.columns]
    missing = [c for c in REQUIRED if c not in df.columns]
    if missing:
        raise DomainError(f"Missing columns: {', '.join(missing)}")
    if len(df) > MAX_ROWS:
        raise DomainError(f"At most {MAX_ROWS} rows per file")
    return df


def import_measurements(db: Session, user: User, filename: str, content: bytes) -> ImportResult:
    df = read_table(filename, content)
    service = RiskService(db)
    if "measured_at" in df.columns:
        df["measured_at"] = pd.to_datetime(df["measured_at"], errors="coerce", utc=True)
        df = df.sort_values("measured_at", na_position="last")
    imported, errors = 0, []
    for i, row in df.iterrows():
        payload = {k: row[k] for k in REQUIRED}
        for opt in ["blood_sugar_unit", "body_temp_unit"]:
            if opt in df.columns and pd.notna(row[opt]):
                payload[opt] = str(row[opt]).strip()
        if "measured_at" in df.columns and pd.notna(row["measured_at"]):
            payload["measured_at"] = row["measured_at"].to_pydatetime()
        try:
            data = MeasurementIn.model_validate(payload)
            service.assess_and_store(user, data, source="import")
            imported += 1
        except (ValidationError, DomainError) as exc:
            msg = exc.errors()[0]["msg"] if isinstance(exc, ValidationError) else exc.message
            errors.append(f"row {int(i) + 2}: {msg}")
    return ImportResult(imported=imported, errors=errors)
