"""Metrics shared by cross-validation and the held-out test set."""

from __future__ import annotations

import numpy as np
from sklearn.metrics import (
    accuracy_score,
    confusion_matrix,
    f1_score,
    make_scorer,
    precision_recall_fscore_support,
    recall_score,
    roc_auc_score,
)

from .config import SHORT_LABELS

HIGH = 2


def high_risk_recall(y_true, y_pred) -> float:
    return recall_score(y_true, y_pred, labels=[HIGH], average="macro", zero_division=0)


CV_SCORING = {
    "accuracy": "accuracy",
    "f1_macro": "f1_macro",
    "recall_high": make_scorer(high_risk_recall),
}


def test_metrics(y_true: np.ndarray, proba: np.ndarray) -> dict:
    y_pred = proba.argmax(axis=1)
    p, r, f, s = precision_recall_fscore_support(y_true, y_pred, labels=[0, 1, 2], zero_division=0)
    return {
        "accuracy": float(accuracy_score(y_true, y_pred)),
        "f1_macro": float(f1_score(y_true, y_pred, average="macro")),
        "recall_high": float(high_risk_recall(y_true, y_pred)),
        "roc_auc_ovr": float(roc_auc_score(y_true, proba, multi_class="ovr")),
        "per_class": {
            SHORT_LABELS[i]: {
                "precision": float(p[i]),
                "recall": float(r[i]),
                "f1": float(f[i]),
                "support": int(s[i]),
            }
            for i in range(3)
        },
        "confusion_matrix": confusion_matrix(y_true, y_pred, labels=[0, 1, 2]).tolist(),
    }
