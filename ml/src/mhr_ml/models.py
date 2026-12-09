"""Model factories. Every model exposes fit / predict_proba over raw features."""

from __future__ import annotations

import os

import numpy as np
from sklearn.base import BaseEstimator, ClassifierMixin
from sklearn.ensemble import RandomForestClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.utils.class_weight import compute_class_weight
from xgboost import XGBClassifier

from .config import RANDOM_STATE

os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "2")


def build_ann(
    n_features: int, hidden: tuple[int, ...] = (32, 16), dropout: float = 0.2, learning_rate: float = 1e-3
):
    from tensorflow import keras

    keras.utils.set_random_seed(RANDOM_STATE)
    layers = [keras.Input(shape=(n_features,))]
    for i, units in enumerate(hidden):
        layers.append(keras.layers.Dense(units, activation="relu", name=f"dense_{i + 1}"))
        if dropout and i == 0:
            layers.append(keras.layers.Dropout(dropout))
    layers.append(keras.layers.Dense(3, activation="softmax", name="risk"))
    model = keras.Sequential(layers, name="maternal_risk_ann")
    model.compile(
        optimizer=keras.optimizers.Adam(learning_rate=learning_rate),
        loss="sparse_categorical_crossentropy",
        metrics=["accuracy"],
    )
    return model


class KerasANNClassifier(ClassifierMixin, BaseEstimator):
    """Scikit-learn compatible wrapper so the ANN can join cross-validation."""

    def __init__(
        self,
        hidden=(32, 16),
        dropout=0.2,
        learning_rate=1e-3,
        epochs=400,
        batch_size=16,
        patience=30,
        class_weight="balanced",
        verbose=0,
    ):
        self.hidden = hidden
        self.dropout = dropout
        self.learning_rate = learning_rate
        self.epochs = epochs
        self.batch_size = batch_size
        self.patience = patience
        self.class_weight = class_weight
        self.verbose = verbose

    def fit(self, X, y):
        from tensorflow import keras

        self.scaler_ = StandardScaler().fit(X)
        Xs = self.scaler_.transform(X)
        self.classes_ = np.array([0, 1, 2])
        weights = None
        if self.class_weight == "balanced":
            w = compute_class_weight("balanced", classes=self.classes_, y=y)
            weights = dict(enumerate(w))
        self.model_ = build_ann(X.shape[1], self.hidden, self.dropout, self.learning_rate)
        stop = keras.callbacks.EarlyStopping(
            monitor="val_loss", patience=self.patience, restore_best_weights=True
        )
        self.history_ = self.model_.fit(
            Xs,
            y,
            epochs=self.epochs,
            batch_size=self.batch_size,
            validation_split=0.15,
            class_weight=weights,
            callbacks=[stop],
            verbose=self.verbose,
        ).history
        return self

    def predict_proba(self, X):
        return self.model_.predict(self.scaler_.transform(X), verbose=0)

    def predict(self, X):
        return self.predict_proba(X).argmax(axis=1)


def build_models() -> dict[str, object]:
    return {
        "ann": KerasANNClassifier(),
        "logreg": Pipeline(
            [
                ("scale", StandardScaler()),
                ("clf", LogisticRegression(max_iter=2000, class_weight="balanced")),
            ]
        ),
        "random_forest": RandomForestClassifier(
            n_estimators=300,
            min_samples_leaf=2,
            class_weight="balanced",
            random_state=RANDOM_STATE,
        ),
        "xgboost": XGBClassifier(
            n_estimators=300,
            max_depth=3,
            learning_rate=0.05,
            subsample=0.9,
            colsample_bytree=0.9,
            objective="multi:softprob",
            eval_metric="mlogloss",
            random_state=RANDOM_STATE,
        ),
    }


DISPLAY_NAMES = {
    "ann": "ANN (Keras)",
    "logreg": "Logistic Regression",
    "random_forest": "Random Forest",
    "xgboost": "XGBoost",
}
