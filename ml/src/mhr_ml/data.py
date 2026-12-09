"""Loading and cleaning the UCI Maternal Health Risk dataset."""

from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path

import numpy as np
import pandas as pd
from sklearn.model_selection import train_test_split

from .config import (
    DATA_PATH,
    FEATURES,
    LABEL_TO_ID,
    RANDOM_STATE,
    TARGET,
    TEST_SIZE,
    VALID_RANGES,
)


@dataclass
class CleaningReport:
    raw_rows: int
    duplicate_rows: int
    out_of_range_rows: int
    clean_rows: int
    class_counts: dict[str, int] = field(default_factory=dict)

    def as_dict(self) -> dict:
        return {
            "raw_rows": self.raw_rows,
            "duplicate_rows": self.duplicate_rows,
            "out_of_range_rows": self.out_of_range_rows,
            "clean_rows": self.clean_rows,
            "class_counts": self.class_counts,
        }


def load_raw(path: Path | str = DATA_PATH) -> pd.DataFrame:
    # The UCI file starts with a UTF-8 BOM.
    df = pd.read_csv(path, encoding="utf-8-sig")
    missing = set(FEATURES + [TARGET]) - set(df.columns)
    if missing:
        raise ValueError(f"Dataset is missing columns: {sorted(missing)}")
    return df[FEATURES + [TARGET]]


def out_of_range_mask(df: pd.DataFrame) -> pd.Series:
    mask = pd.Series(False, index=df.index)
    for col, (low, high) in VALID_RANGES.items():
        mask |= (df[col] < low) | (df[col] > high)
    return mask


def clean(df: pd.DataFrame, drop_duplicates: bool = True) -> tuple[pd.DataFrame, CleaningReport]:
    """Remove exact duplicates and physiologically impossible rows.

    More than half of the raw rows are exact duplicates. Keeping them lets the
    same patient appear in both train and test folds and inflates every metric,
    so they are dropped before any split.
    """
    raw_rows = len(df)
    dup_mask = df.duplicated()
    out = df.loc[~dup_mask] if drop_duplicates else df
    bad = out_of_range_mask(out)
    out = out.loc[~bad].reset_index(drop=True)
    report = CleaningReport(
        raw_rows=raw_rows,
        duplicate_rows=int(dup_mask.sum()),
        out_of_range_rows=int(bad.sum()),
        clean_rows=len(out),
        class_counts={k: int(v) for k, v in out[TARGET].value_counts().items()},
    )
    return out, report


def to_xy(df: pd.DataFrame) -> tuple[np.ndarray, np.ndarray]:
    X = df[FEATURES].to_numpy(dtype=np.float32)
    y = df[TARGET].map(LABEL_TO_ID).to_numpy(dtype=np.int64)
    return X, y


def split(X: np.ndarray, y: np.ndarray):
    return train_test_split(X, y, test_size=TEST_SIZE, stratify=y, random_state=RANDOM_STATE)
