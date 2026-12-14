# Maternal Health Risk

**Pregnancy risk tracking with an explainable neural network.** Patients log six vital signs from a Flutter app. A FastAPI service rates the risk as low, mid or high, explains each result with SHAP, adds rule-based clinical alerts, and keeps a history in PostgreSQL that can be charted or exported as a PDF for the next check-up.

![CI](https://github.com/tabarak402/maternal-health-risk/actions/workflows/ci.yml/badge.svg)
![Python](https://img.shields.io/badge/python-3.12-blue)
![Flutter](https://img.shields.io/badge/flutter-3.50-02569B)
![License](https://img.shields.io/badge/license-MIT-green)

> **Medical disclaimer.** This is an educational project. It is not a medical device and does not give a diagnosis.

| Home | Result with SHAP explanation | Trends | Turkish UI |
| --- | --- | --- | --- |
| <img src="docs/screenshots/home.png" width="200"> | <img src="docs/screenshots/result.png" width="200"> | <img src="docs/screenshots/trends.png" width="200"> | <img src="docs/screenshots/result-tr.png" width="200"> |

## Highlights

- **Honest evaluation.** 562 of the dataset's 1014 rows are exact duplicates. Removing them drops Random Forest macro-F1 from 0.86 to 0.57, which shows most published 90 %+ scores are leakage. The pipeline deduplicates first and reports both numbers. [Model card](docs/model-card.md)
- **Four models compared** with stratified 5-fold CV and a held-out test set: Keras ANN (served), Logistic Regression, Random Forest, XGBoost.
- **Explainable predictions.** Exact Kernel SHAP for every prediction ("blood pressure pushed this towards high risk"), stored with the result.
- **Clinical guard rails.** Rule-based alerts (BP ≥ 140/90 mmHg, fever, pulse, glucose, repeated high risk) work independently of the model.
- **Full product, not a notebook.** JWT auth, per-user history, unit conversion (mg/dL ↔ mmol/L, °C ↔ °F), trend charts, CSV/Excel import, PDF reports in English and Turkish.
- **Engineering.** Layered FastAPI backend (routers → services → repositories), Alembic migrations, 96 % test coverage on PostgreSQL in CI, Docker Compose, Riverpod + go_router Flutter app with widget tests, localisation in two languages.

## Architecture

```mermaid
flowchart LR
    APP["Flutter app<br/>(Android · iOS · web)"] -- "REST + JWT" --> API["FastAPI<br/>services · repositories"]
    API --> DB[("PostgreSQL")]
    API --> REG["Model registry<br/>ANN · XGBoost · RF · LogReg<br/>+ SHAP"]
    TRAIN["ml/ training pipeline"] --> ART[["versioned artifacts"]] --> REG
```

More diagrams (use cases, ER, class, sequence, activity) are in [docs/architecture.md](docs/architecture.md).

## Results

Held-out test set (91 unique records). The ANN is served by default.

| Model | Accuracy | Macro F1 | High-risk recall | ROC AUC |
| --- | --- | --- | --- | --- |
| **ANN (Keras)** | 0.66 | 0.62 | 0.78 | 0.79 |
| Logistic Regression | 0.60 | 0.58 | 0.61 | 0.79 |
| Random Forest | 0.71 | 0.62 | 0.87 | 0.79 |
| XGBoost | 0.66 | 0.56 | 0.70 | 0.79 |

| Duplicate leakage | Model comparison | What drives "high risk" (SHAP) |
| --- | --- | --- |
| <img src="ml/reports/figures/01_duplicate_leakage.png" width="260"> | <img src="ml/reports/figures/04_model_comparison.png" width="260"> | <img src="ml/reports/figures/08_ann_shap_high_risk.png" width="260"> |

## Quick start

### 1. Run the API and database with Docker

```bash
cp .env.example .env
docker compose up --build
# API docs: http://localhost:8000/docs
docker compose exec api python -m app.scripts.seed_demo   # optional demo data
```

The demo account is `demo@example.com` / `demo1234`, with two months of measurements.

### 2. Run the mobile app

```bash
cd mobile
flutter pub get
flutter run                                   # Android emulator uses 10.0.2.2:8000
flutter run -d chrome                         # web
flutter run --dart-define=API_URL=http://192.168.1.20:8000   # real phone on your Wi-Fi
```

### 3. Retrain the models (optional)

```bash
cd ml
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
PYTHONPATH=src python -m mhr_ml.train

# optional experiment tracking
pip install -r requirements-tracking.txt
PYTHONPATH=src python -m mhr_ml.train --mlflow
mlflow ui --backend-store-uri sqlite:///mlflow.db
```

Training is seeded, so it reproduces the numbers above. It regenerates `ml/artifacts/`, `ml/reports/metrics.json`, `ml/reports/model_comparison.csv` and the figures.

### Backend without Docker

```bash
cd backend
python -m venv .venv && source .venv/bin/activate
pip install -r requirements-dev.txt
alembic upgrade head                 # SQLite by default, set DATABASE_URL for PostgreSQL
uvicorn app.main:app --reload
pytest --cov
```

## API

| Method | Path | Description |
| --- | --- | --- |
| POST | `/api/v1/auth/register` | Create an account |
| POST | `/api/v1/auth/login` | Get a JWT (`/auth/token` is the OAuth2 form used by Swagger) |
| GET / PUT | `/api/v1/users/me` | Profile, age and pregnancy week |
| POST | `/api/v1/measurements` | Store vital signs, return risk, probabilities, SHAP and alerts |
| GET | `/api/v1/measurements` | Paginated history |
| GET / DELETE | `/api/v1/measurements/{id}` | One measurement |
| GET | `/api/v1/measurements/stats?days=90` | Series and counts for charts |
| POST | `/api/v1/measurements/import` | Bulk import from `.csv` / `.xlsx` |
| GET | `/api/v1/reports/pdf?days=30&lang=tr` | PDF report ([sample](docs/sample-report-tr.pdf)) |
| GET | `/api/v1/models` | Trained models and their metrics |
| POST | `/api/v1/predict` | Anonymous one-off prediction, nothing stored |
| GET | `/api/v1/health` | Liveness and database check |

<details>
<summary>Example: <code>POST /api/v1/measurements</code></summary>

```json
{
  "systolic_bp": 150, "diastolic_bp": 96,
  "blood_sugar": 8.4, "blood_sugar_unit": "mmol/L",
  "body_temp": 38.3, "body_temp_unit": "C",
  "heart_rate": 96
}
```

```json
{
  "id": 32,
  "measured_at": "2026-12-04T11:37:46Z",
  "prediction": {
    "risk_level": "high",
    "probabilities": {"low": 0.004, "mid": 0.056, "high": 0.940},
    "explanation": [
      {"feature": "systolic_bp", "value": 150, "contribution": 0.2106},
      {"feature": "heart_rate", "value": 96, "contribution": 0.1858}
    ],
    "alerts": [
      {"code": "hypertension", "severity": "warning"},
      {"code": "fever", "severity": "warning"},
      {"code": "high_risk", "severity": "warning"}
    ],
    "model": {"name": "ann", "version": "1.0.0"}
  }
}
```

The explanation lists all six features; it is shortened here.
</details>

## Repository layout

```
maternal-health-risk/
├── ml/            data, training pipeline (mhr_ml), artifacts, reports and figures
├── backend/       FastAPI app: api/ services/ repositories/ models/ ml/, Alembic, tests
├── mobile/        Flutter app: core/ data/ features/ shared/ l10n/, widget tests
├── docs/          architecture and UML, model card, screenshots, sample report
├── docker-compose.yml
└── .github/workflows/ci.yml   lint · ML tests · backend tests on PostgreSQL · Flutter · Docker build
```

## Dataset

[Maternal Health Risk](https://archive.ics.uci.edu/dataset/863/maternal+health+risk), UCI Machine Learning Repository, licensed under CC BY 4.0. A copy is included in `ml/data/` for reproducibility.

## Türkçe özet

Bu proje, hamilelikte altı ölçümden (yaş, büyük ve küçük tansiyon, kan şekeri, vücut ısısı, nabız) risk seviyesini tahmin eden, sonucu SHAP ile açıklayan ve ölçüm geçmişini takip eden uçtan uca bir sistemdir. Ayrıntılar için [docs/README.tr.md](docs/README.tr.md).

## License

[MIT](LICENSE)

## Author

**tabarak402**: [github.com/tabarak402](https://github.com/tabarak402)