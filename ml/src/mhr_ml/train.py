"""End-to-end training: clean -> leakage check -> CV -> test -> explain -> save.

Usage:
    python -m mhr_ml.train            # from ml/ with src on PYTHONPATH
    python -m mhr_ml.train --mlflow   # also log runs to ./mlruns
"""

from __future__ import annotations

import argparse
import json
import shutil
from datetime import UTC, datetime

import joblib
import numpy as np
import pandas as pd
import shap
from sklearn.base import clone
from sklearn.cluster import KMeans
from sklearn.ensemble import RandomForestClassifier
from sklearn.model_selection import StratifiedKFold, cross_validate

from . import __version__, plots
from .config import (
    ARTIFACTS_DIR,
    CV_FOLDS,
    FEATURES,
    FIGURES_DIR,
    LABELS,
    RANDOM_STATE,
    REPORTS_DIR,
    SHORT_LABELS,
    VALID_RANGES,
)
from .data import clean, load_raw, split, to_xy
from .evaluate import CV_SCORING, test_metrics
from .models import DISPLAY_NAMES, build_models

PRIMARY_MODEL = "ann"


def leakage_experiment(raw: pd.DataFrame) -> dict:
    """Same model, same CV, with and without the duplicate rows."""
    cv = StratifiedKFold(CV_FOLDS, shuffle=True, random_state=RANDOM_STATE)
    out = {}
    for name, drop in [("with_duplicates", False), ("deduplicated", True)]:
        df, _ = clean(raw, drop_duplicates=drop)
        X, y = to_xy(df)
        rf = RandomForestClassifier(n_estimators=300, random_state=RANDOM_STATE)
        scores = cross_validate(rf, X, y, cv=cv, scoring=CV_SCORING)
        out[name] = {
            "rows": len(df),
            "accuracy": float(scores["test_accuracy"].mean()),
            "f1_macro": float(scores["test_f1_macro"].mean()),
            "recall_high": float(scores["test_recall_high"].mean()),
        }
    return out


def shap_background(X_train: np.ndarray, k: int = 20) -> np.ndarray:
    km = KMeans(n_clusters=k, n_init=10, random_state=RANDOM_STATE).fit(X_train)
    return km.cluster_centers_.astype(np.float32)


def save_artifact(name: str, model, metrics: dict, cv: dict, background: np.ndarray) -> None:
    target = ARTIFACTS_DIR / name
    if target.exists():
        shutil.rmtree(target)
    target.mkdir(parents=True)
    if name == "ann":
        model.model_.save(target / "model.keras")
        joblib.dump(model.scaler_, target / "scaler.joblib")
        kind = "keras"
    else:
        joblib.dump(model, target / "model.joblib")
        kind = "sklearn"
    np.save(target / "shap_background.npy", background)
    metadata = {
        "name": name,
        "display_name": DISPLAY_NAMES[name],
        "kind": kind,
        "version": __version__,
        "trained_at": datetime.now(UTC).isoformat(timespec="seconds"),
        "features": FEATURES,
        "labels": LABELS,
        "feature_units": {
            "Age": "years",
            "SystolicBP": "mmHg",
            "DiastolicBP": "mmHg",
            "BS": "mmol/L",
            "BodyTemp": "degF",
            "HeartRate": "bpm",
        },
        "valid_ranges": VALID_RANGES,
        "cv_metrics": cv,
        "test_metrics": metrics,
    }
    (target / "metadata.json").write_text(json.dumps(metadata, indent=2))


def main(argv: list[str] | None = None) -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--mlflow", action="store_true", help="log runs to MLflow")
    args = parser.parse_args(argv)

    FIGURES_DIR.mkdir(parents=True, exist_ok=True)
    ARTIFACTS_DIR.mkdir(parents=True, exist_ok=True)

    raw = load_raw()
    df, report = clean(raw)
    print(f"[data] {report.as_dict()}")

    leak = leakage_experiment(raw)
    print(f"[leakage] {json.dumps(leak)}")
    plots.leakage(leak, FIGURES_DIR / "01_duplicate_leakage.png")
    plots.class_distribution(raw, df, FIGURES_DIR / "02_class_distribution.png")
    plots.correlation_heatmap(df, FIGURES_DIR / "03_correlation.png")

    X, y = to_xy(df)
    X_train, X_test, y_train, y_test = split(X, y)
    background = shap_background(X_train)
    cv = StratifiedKFold(CV_FOLDS, shuffle=True, random_state=RANDOM_STATE)

    rows, fitted, all_metrics = [], {}, {}
    for name, model in build_models().items():
        print(f"[train] {name}: {CV_FOLDS}-fold CV ...")
        cvs = cross_validate(clone(model), X_train, y_train, cv=cv, scoring=CV_SCORING)
        cv_summary = {
            k.removeprefix("test_"): {"mean": float(v.mean()), "std": float(v.std())}
            for k, v in cvs.items()
            if k.startswith("test_")
        }
        model.fit(X_train, y_train)
        proba = model.predict_proba(X_test)
        metrics = test_metrics(y_test, proba)
        fitted[name], all_metrics[name] = model, metrics
        save_artifact(name, model, metrics, cv_summary, background)
        rows.append(
            {
                "model": DISPLAY_NAMES[name],
                "key": name,
                **{f"cv_{k}": round(v["mean"], 3) for k, v in cv_summary.items()},
                **{f"cv_{k}_std": round(v["std"], 3) for k, v in cv_summary.items()},
                **{
                    f"test_{k}": round(metrics[k], 3)
                    for k in ["accuracy", "f1_macro", "recall_high", "roc_auc_ovr"]
                },
            }
        )
        print(
            f"[test]  {name}: acc={metrics['accuracy']:.3f} "
            f"f1={metrics['f1_macro']:.3f} recall_high={metrics['recall_high']:.3f}"
        )

        if args.mlflow:
            import mlflow

            mlflow.set_experiment("maternal-health-risk")
            with mlflow.start_run(run_name=name):
                mlflow.log_params(
                    {
                        "model": name,
                        **{
                            k: v
                            for k, v in model.get_params().items()
                            if isinstance(v, (int, float, str)) and len(str(v)) < 200
                        },
                    }
                )
                mlflow.log_metrics({f"cv_{k}": v["mean"] for k, v in cv_summary.items()})
                mlflow.log_metrics(
                    {f"test_{k}": metrics[k] for k in ["accuracy", "f1_macro", "recall_high", "roc_auc_ovr"]}
                )
                mlflow.log_artifacts(str(ARTIFACTS_DIR / name), artifact_path="model")

    table = pd.DataFrame(rows)
    table.to_csv(REPORTS_DIR / "model_comparison.csv", index=False)
    plots.model_comparison(table, FIGURES_DIR / "04_model_comparison.png")

    ann = fitted[PRIMARY_MODEL]
    plots.training_history(ann.history_, FIGURES_DIR / "05_ann_training_history.png")
    plots.confusion(
        all_metrics["ann"]["confusion_matrix"],
        "ANN confusion matrix (test set)",
        FIGURES_DIR / "06_ann_confusion_matrix.png",
    )
    plots.roc_ovr(
        y_test, ann.predict_proba(X_test), "ANN ROC curves (one-vs-rest)", FIGURES_DIR / "07_ann_roc.png"
    )

    print("[shap] explaining ANN on the test set ...")
    explainer = shap.KernelExplainer(ann.predict_proba, background)
    sv = explainer.shap_values(X_test, nsamples=200, silent=True)
    high = sv[:, :, 2] if np.ndim(sv) == 3 else sv[2]
    import matplotlib.pyplot as plt

    shap.summary_plot(high, X_test, feature_names=FEATURES, show=False)
    plt.title("What pushes the ANN towards HIGH risk (SHAP)")
    plt.tight_layout()
    plt.savefig(FIGURES_DIR / "08_ann_shap_high_risk.png", dpi=150)
    plt.close()

    summary = {
        "trained_at": datetime.now(UTC).isoformat(timespec="seconds"),
        "version": __version__,
        "data": report.as_dict(),
        "leakage_experiment": leak,
        "primary_model": PRIMARY_MODEL,
        "split": {"train": int(len(y_train)), "test": int(len(y_test))},
        "models": all_metrics,
        "labels": SHORT_LABELS,
    }
    (REPORTS_DIR / "metrics.json").write_text(json.dumps(summary, indent=2))
    print(table.to_string(index=False))


if __name__ == "__main__":
    main()
