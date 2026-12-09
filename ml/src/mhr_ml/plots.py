"""Figures written to ml/reports/figures for the README and the course report."""

from __future__ import annotations

from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402
import pandas as pd  # noqa: E402
import seaborn as sns  # noqa: E402
from sklearn.metrics import roc_curve  # noqa: E402

from .config import FEATURES, SHORT_LABELS, TARGET  # noqa: E402

COLORS = {"low": "#2a9d8f", "mid": "#e9c46a", "high": "#e76f51"}
plt.rcParams.update({"figure.dpi": 120, "axes.spines.top": False, "axes.spines.right": False})


def _save(fig, path: Path) -> None:
    fig.tight_layout()
    fig.savefig(path, dpi=150)
    plt.close(fig)


def class_distribution(raw: pd.DataFrame, clean: pd.DataFrame, path: Path) -> None:
    order = ["low risk", "mid risk", "high risk"]
    data = pd.DataFrame(
        {
            "Raw (1014 rows)": raw[TARGET].value_counts().reindex(order),
            f"Deduplicated ({len(clean)} rows)": clean[TARGET].value_counts().reindex(order),
        }
    )
    fig, ax = plt.subplots(figsize=(7, 4))
    data.T.plot.bar(ax=ax, color=list(COLORS.values()), rot=0)
    ax.set_ylabel("Rows")
    ax.set_title("Class distribution before and after removing duplicates")
    ax.legend(title="Risk level", frameon=False)
    _save(fig, path)


def correlation_heatmap(df: pd.DataFrame, path: Path) -> None:
    fig, ax = plt.subplots(figsize=(6.5, 5.5))
    sns.heatmap(
        df[FEATURES].corr(),
        annot=True,
        fmt=".2f",
        cmap="RdBu_r",
        vmin=-1,
        vmax=1,
        square=True,
        ax=ax,
        cbar_kws={"shrink": 0.8},
    )
    ax.set_title("Feature correlation (deduplicated data)")
    _save(fig, path)


def training_history(history: dict, path: Path) -> None:
    fig, axes = plt.subplots(1, 2, figsize=(11, 4))
    for ax, key, title in [(axes[0], "accuracy", "Accuracy"), (axes[1], "loss", "Loss")]:
        ax.plot(history[key], label="Train")
        ax.plot(history[f"val_{key}"], label="Validation")
        ax.set_title(f"ANN {title.lower()} per epoch")
        ax.set_xlabel("Epoch")
        ax.set_ylabel(title)
        ax.legend(frameon=False)
    _save(fig, path)


def confusion(cm: list[list[int]], title: str, path: Path) -> None:
    fig, ax = plt.subplots(figsize=(5, 4.3))
    sns.heatmap(
        np.array(cm),
        annot=True,
        fmt="d",
        cmap="Blues",
        cbar=False,
        xticklabels=SHORT_LABELS,
        yticklabels=SHORT_LABELS,
        ax=ax,
    )
    ax.set_xlabel("Predicted")
    ax.set_ylabel("Actual")
    ax.set_title(title)
    _save(fig, path)


def roc_ovr(y_true: np.ndarray, proba: np.ndarray, title: str, path: Path) -> None:
    fig, ax = plt.subplots(figsize=(5.5, 4.5))
    for i, name in enumerate(SHORT_LABELS):
        fpr, tpr, _ = roc_curve((y_true == i).astype(int), proba[:, i])
        ax.plot(fpr, tpr, color=COLORS[name], lw=2, label=f"{name} risk")
    ax.plot([0, 1], [0, 1], "--", color="grey", lw=1)
    ax.set_xlabel("False positive rate")
    ax.set_ylabel("True positive rate")
    ax.set_title(title)
    ax.legend(frameon=False)
    _save(fig, path)


def model_comparison(table: pd.DataFrame, path: Path) -> None:
    metrics = ["accuracy", "f1_macro", "recall_high"]
    labels = {"accuracy": "Accuracy", "f1_macro": "Macro F1", "recall_high": "High-risk recall"}
    fig, ax = plt.subplots(figsize=(8, 4.2))
    x = np.arange(len(table))
    width = 0.26
    palette = ["#264653", "#2a9d8f", "#e76f51"]
    for j, m in enumerate(metrics):
        ax.bar(x + (j - 1) * width, table[f"test_{m}"], width, label=labels[m], color=palette[j])
    ax.set_xticks(x, table["model"])
    ax.set_ylim(0, 1)
    ax.set_ylabel("Score on held-out test set")
    ax.set_title("Model comparison (deduplicated data)")
    ax.legend(frameon=False, ncols=3, loc="upper center", bbox_to_anchor=(0.5, -0.12))
    _save(fig, path)


def leakage(result: dict, path: Path) -> None:
    fig, ax = plt.subplots(figsize=(6, 3.8))
    names = ["With duplicates\n(1014 rows)", "Deduplicated\n(452 rows)"]
    vals = [result["with_duplicates"]["f1_macro"], result["deduplicated"]["f1_macro"]]
    bars = ax.bar(names, vals, color=["#adb5bd", "#e76f51"], width=0.5)
    ax.bar_label(bars, fmt="%.2f")
    ax.set_ylim(0, 1)
    ax.set_ylabel("Macro F1 (5-fold CV)")
    ax.set_title("Duplicate rows inflate Random Forest scores")
    _save(fig, path)
