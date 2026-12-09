"""Shared constants for the ML pipeline."""

from pathlib import Path

ML_ROOT = Path(__file__).resolve().parents[2]
DATA_PATH = ML_ROOT / "data" / "maternal_health_risk.csv"
ARTIFACTS_DIR = ML_ROOT / "artifacts"
REPORTS_DIR = ML_ROOT / "reports"
FIGURES_DIR = REPORTS_DIR / "figures"

FEATURES = ["Age", "SystolicBP", "DiastolicBP", "BS", "BodyTemp", "HeartRate"]
TARGET = "RiskLevel"

# Class order is fixed everywhere: index 0 = low, 1 = mid, 2 = high.
LABELS = ["low risk", "mid risk", "high risk"]
LABEL_TO_ID = {label: i for i, label in enumerate(LABELS)}
SHORT_LABELS = ["low", "mid", "high"]

# Physiologically plausible ranges. Rows outside them are treated as data errors.
VALID_RANGES = {
    "Age": (10, 70),
    "SystolicBP": (70, 200),
    "DiastolicBP": (40, 130),
    "BS": (3.0, 25.0),
    "BodyTemp": (95.0, 106.0),
    "HeartRate": (40, 180),
}

RANDOM_STATE = 42
TEST_SIZE = 0.2
CV_FOLDS = 5
