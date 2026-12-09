import numpy as np
import pandas as pd
import pytest

from mhr_ml.config import FEATURES, LABELS, TARGET
from mhr_ml.data import clean, load_raw, split, to_xy
from mhr_ml.evaluate import high_risk_recall
from mhr_ml.evaluate import test_metrics as compute_test_metrics


@pytest.fixture(scope="module")
def raw():
    return load_raw()


def test_raw_shape(raw):
    assert list(raw.columns) == FEATURES + [TARGET]
    assert len(raw) == 1014
    assert set(raw[TARGET]) == set(LABELS)


def test_clean_removes_duplicates_and_impossible_values(raw):
    df, report = clean(raw)
    assert report.duplicate_rows == 562
    assert not df.duplicated().any()
    assert df["HeartRate"].min() >= 40
    assert report.clean_rows == len(df) == 451
    assert sum(report.class_counts.values()) == len(df)


def test_clean_keeps_duplicates_when_asked(raw):
    df, _ = clean(raw, drop_duplicates=False)
    assert df.duplicated().sum() > 500


def test_split_is_stratified(raw):
    df, _ = clean(raw)
    X, y = to_xy(df)
    _, _, y_train, y_test = split(X, y)
    for cls in range(3):
        assert abs((y_train == cls).mean() - (y_test == cls).mean()) < 0.03


def test_label_encoding_order():
    df = pd.DataFrame([[25, 120, 80, 7.0, 98.0, 70, "high risk"]], columns=FEATURES + [TARGET])
    _, y = to_xy(df)
    assert y.tolist() == [2]


def test_metrics_perfect_prediction():
    y = np.array([0, 1, 2, 2])
    proba = np.eye(3)[y]
    m = compute_test_metrics(y, proba)
    assert m["accuracy"] == 1.0
    assert m["recall_high"] == 1.0
    assert high_risk_recall(y, np.array([0, 1, 2, 0])) == 0.5
