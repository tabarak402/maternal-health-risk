"""Loads trained artifacts from ml/artifacts and serves predictions.

Every model is wrapped behind the same `RiskModel` interface (Strategy pattern),
so the API does not care whether the active model is the Keras ANN or a
scikit-learn / XGBoost pipeline. The registry is a process-wide singleton:
models are loaded once and reused for every request.
"""

from __future__ import annotations

import json
import logging
import os
import threading
from dataclasses import dataclass
from pathlib import Path
from typing import Protocol

import joblib
import numpy as np

os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "2")
log = logging.getLogger(__name__)

LABELS = ["low", "mid", "high"]
FEATURES = ["Age", "SystolicBP", "DiastolicBP", "BS", "BodyTemp", "HeartRate"]


class RiskModel(Protocol):
    name: str
    metadata: dict

    def predict_proba(self, X: np.ndarray) -> np.ndarray: ...


@dataclass
class KerasRiskModel:
    name: str
    metadata: dict
    path: Path

    def __post_init__(self) -> None:
        from tensorflow import keras

        self._model = keras.models.load_model(self.path / "model.keras")
        self._scaler = joblib.load(self.path / "scaler.joblib")

    def predict_proba(self, X: np.ndarray) -> np.ndarray:
        return np.asarray(self._model(self._scaler.transform(X), training=False))


@dataclass
class SklearnRiskModel:
    name: str
    metadata: dict
    path: Path

    def __post_init__(self) -> None:
        self._model = joblib.load(self.path / "model.joblib")

    def predict_proba(self, X: np.ndarray) -> np.ndarray:
        return self._model.predict_proba(X)


class ModelRegistry:
    _instance: ModelRegistry | None = None
    _lock = threading.Lock()

    def __init__(self, model_dir: Path) -> None:
        self.model_dir = Path(model_dir)
        self._models: dict[str, RiskModel] = {}
        self._backgrounds: dict[str, np.ndarray] = {}
        self._explainers: dict[str, object] = {}

    @classmethod
    def instance(cls, model_dir: Path) -> ModelRegistry:
        with cls._lock:
            if cls._instance is None or cls._instance.model_dir != Path(model_dir):
                cls._instance = cls(model_dir)
            return cls._instance

    def available(self) -> dict[str, dict]:
        out = {}
        for meta_path in sorted(self.model_dir.glob("*/metadata.json")):
            meta = json.loads(meta_path.read_text())
            out[meta["name"]] = meta
        return out

    def get(self, name: str) -> RiskModel:
        if name not in self._models:
            with self._lock:
                if name not in self._models:
                    path = self.model_dir / name
                    meta_file = path / "metadata.json"
                    if not meta_file.exists():
                        raise KeyError(f"Unknown model '{name}'")
                    meta = json.loads(meta_file.read_text())
                    cls = KerasRiskModel if meta["kind"] == "keras" else SklearnRiskModel
                    self._models[name] = cls(name=name, metadata=meta, path=path)
                    self._backgrounds[name] = np.load(path / "shap_background.npy")
                    log.info("Loaded model %s v%s", name, meta["version"])
        return self._models[name]

    def explain(self, name: str, x: np.ndarray, class_index: int) -> list[float]:
        """Exact Kernel SHAP values for one row, towards `class_index`.

        With six features, Kernel SHAP enumerates all 2^6 feature coalitions,
        so the result is exact and deterministic.
        """
        import shap

        model = self.get(name)
        if name not in self._explainers:
            self._explainers[name] = shap.KernelExplainer(model.predict_proba, self._backgrounds[name])
        values = self._explainers[name].shap_values(x.reshape(1, -1), nsamples=128, silent=True)
        values = np.asarray(values)
        # shap >= 0.45 returns (rows, features, classes)
        row = values[0, :, class_index] if values.ndim == 3 else values[class_index][0]
        return [float(v) for v in row]
