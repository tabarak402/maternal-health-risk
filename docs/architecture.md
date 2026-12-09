# Architecture and UML

All diagrams are written in [Mermaid](https://mermaid.js.org/), so GitHub renders them and they stay in sync with the code. Export any of them as PNG/SVG from the [Mermaid Live Editor](https://mermaid.live) for the course report.

## 1. Components and deployment

```mermaid
flowchart LR
    subgraph Device["Phone / browser"]
        APP["Flutter app<br/>Riverpod · go_router · dio · fl_chart"]
        SS[("Secure storage<br/>JWT, language")]
        APP --- SS
    end

    subgraph Docker["docker compose"]
        subgraph API["FastAPI container"]
            R["Routers<br/>/auth /users /measurements<br/>/reports /models /predict /health"]
            S["Services<br/>Auth · Risk · Stats · Report · Import"]
            REPO["Repositories<br/>SQLAlchemy 2"]
            REG["ModelRegistry (singleton)<br/>Keras ANN · XGBoost · RF · LogReg<br/>+ SHAP KernelExplainer"]
            R --> S --> REPO
            S --> REG
        end
        DB[("PostgreSQL 16<br/>Alembic migrations")]
        REPO --> DB
    end

    ART[["ml/artifacts<br/>model.keras · *.joblib · metadata.json"]]
    TRAIN["ml/ training pipeline<br/>python -m mhr_ml.train"]

    APP -- "HTTPS + JWT (JSON)" --> R
    TRAIN -- writes --> ART
    ART -- "loaded at startup" --> REG
```

## 2. Use cases

```mermaid
flowchart LR
    P(["Patient"])
    SYS(["Risk model<br/>(system actor)"])

    subgraph App["Pregnancy Risk app"]
        UC1["UC1 Register"]
        UC2["UC2 Sign in / out"]
        UC3["UC3 Enter vital signs"]
        UC4["UC4 View risk, probabilities<br/>and SHAP explanation"]
        UC5["UC5 Browse / delete history"]
        UC6["UC6 View trends"]
        UC7["UC7 Update profile<br/>(pregnancy date, language)"]
        UC8["UC8 Download PDF report"]
        UC9["UC9 Import CSV / Excel"]
    end

    P --- UC1 & UC2 & UC3 & UC5 & UC6 & UC7 & UC8 & UC9
    UC3 -. includes .-> UC4
    UC9 -. includes .-> UC4
    UC4 --- SYS
```

## 3. Domain model (ER)

```mermaid
erDiagram
    USERS ||--o{ MEASUREMENTS : records
    MEASUREMENTS ||--o{ PREDICTIONS : "is scored by"
    MODEL_VERSIONS ||--o{ PREDICTIONS : produces

    USERS {
        int id PK
        string full_name
        string email UK
        string password_hash "bcrypt"
        date birth_date
        date pregnancy_start "nullable"
        string role "patient (doctor reserved)"
        datetime created_at
    }
    MEASUREMENTS {
        int id PK
        int user_id FK
        int systolic_bp "mmHg"
        int diastolic_bp "mmHg"
        float blood_sugar_mmol "mmol/L"
        float body_temp_c "degC"
        int heart_rate "bpm"
        int age_at_measurement
        string source "manual | import"
        datetime measured_at
    }
    PREDICTIONS {
        int id PK
        int measurement_id FK
        int model_version_id FK
        string risk_level "low | mid | high"
        float prob_low
        float prob_mid
        float prob_high
        json explanation "SHAP per feature"
        json alerts "rule-based alerts"
        datetime created_at
    }
    MODEL_VERSIONS {
        int id PK
        string name "ann | xgboost | ..."
        string version
        json metrics "cv + test"
        string trained_at
        bool is_active
    }
```

Predictions are stored apart from measurements so that the same measurement can be re-scored by a newer model without losing history, and every prediction records which model version produced it.

## 4. Class diagram (backend)

```mermaid
classDiagram
    direction LR
    class RiskModel {
        <<interface>>
        +name: str
        +metadata: dict
        +predict_proba(X) ndarray
    }
    class KerasRiskModel
    class SklearnRiskModel
    RiskModel <|.. KerasRiskModel
    RiskModel <|.. SklearnRiskModel

    class ModelRegistry {
        <<singleton>>
        -models: dict
        +instance(model_dir)$ ModelRegistry
        +available() dict
        +get(name) RiskModel
        +explain(name, x, class_index) list
    }
    ModelRegistry o-- RiskModel

    class AuthService {
        +register(UserCreate) User
        +login(email, password) str
    }
    class RiskService {
        +assess_and_store(user, MeasurementIn) Measurement
        +get(user, id) Measurement
        +delete(user, id)
    }
    class UserRepository
    class MeasurementRepository
    class ModelVersionRepository

    AuthService --> UserRepository
    RiskService --> MeasurementRepository
    RiskService --> ModelRegistry
    RiskService ..> ModelVersionRepository
    RiskService ..> Clinical : alerts, unit conversion

    class Clinical {
        <<module>>
        +c_to_f(c) float
        +mgdl_to_mmol(v) float
        +clinical_alerts(...) list
    }
```

Design patterns: **Repository** (data access), **Service layer** (use cases), **Strategy** (`RiskModel` lets the ANN, XGBoost, Random Forest or Logistic Regression be swapped with `ACTIVE_MODEL`), **Singleton** (`ModelRegistry` loads each model once), **Dependency Injection** (FastAPI `Depends` for the DB session and current user), **MVVM-style state** in Flutter with Riverpod notifiers.

## 5. Sequence: sign in

```mermaid
sequenceDiagram
    actor U as Patient
    participant A as Flutter app
    participant API as FastAPI /auth
    participant AS as AuthService
    participant DB as PostgreSQL

    U->>A: email + password
    A->>API: POST /api/v1/auth/login
    API->>AS: login(email, password)
    AS->>DB: SELECT user BY email
    DB-->>AS: user
    AS->>AS: bcrypt.checkpw()
    alt valid
        AS-->>API: JWT (24 h)
        API-->>A: 200 {access_token}
        A->>A: store token in secure storage
        A->>API: GET /users/me (Bearer)
        API-->>A: profile + pregnancy week
    else invalid
        API-->>A: 401 Incorrect email or password
    end
```

## 6. Sequence: record a measurement and get an explained risk

```mermaid
sequenceDiagram
    actor U as Patient
    participant A as Flutter app
    participant API as FastAPI /measurements
    participant RS as RiskService
    participant MR as ModelRegistry
    participant DB as PostgreSQL

    U->>A: BP, sugar (mmol/L or mg/dL), temp (°C or °F), pulse
    A->>A: client-side range validation
    A->>API: POST /api/v1/measurements (Bearer)
    API->>API: Pydantic validation + unit conversion
    API->>RS: assess_and_store(user, data)
    RS->>RS: age from birth date, features in training units
    RS->>MR: predict_proba(x)
    MR-->>RS: [p_low, p_mid, p_high]
    RS->>MR: explain(x, predicted class)
    MR-->>RS: SHAP value per feature
    RS->>DB: previous measurement's risk
    RS->>RS: clinical_alerts(...)
    RS->>DB: INSERT measurement + prediction
    RS-->>API: measurement with prediction
    API-->>A: 201 MeasurementOut
    A-->>U: risk card, alerts, probability bars, "why" chart
```

## 7. Activity: risk assessment

```mermaid
flowchart TD
    A([Vital signs entered]) --> B{Within valid ranges?}
    B -- no --> B1[Show field errors] --> A
    B -- yes --> C[Convert units<br/>mg/dL → mmol/L, °C → °F]
    C --> D[Compute age at measurement]
    D --> E[ANN predicts class probabilities]
    E --> F[SHAP explains predicted class]
    F --> G[Apply clinical rules<br/>BP ≥ 140/90, fever, pulse, sugar,<br/>repeated high risk]
    G --> H[(Save measurement + prediction)]
    H --> I[Show result with disclaimer]
    I --> J{High risk or critical alert?}
    J -- yes --> K[Prominent advice to contact a doctor]
    J -- no --> L([Done])
    K --> L
```

## 8. ML pipeline

```mermaid
flowchart LR
    RAW[("UCI CSV<br/>1014 rows")] --> DEDUP["Drop 562 exact duplicates<br/>+ 1 impossible heart rate"]
    DEDUP --> CLEAN[("451 rows")]
    RAW -. leakage experiment .-> LEAK["RF macro-F1<br/>0.86 with dups vs 0.57 without"]
    CLEAN --> SPLIT["Stratified 80/20 split"]
    SPLIT --> CV["5-fold CV on train<br/>ANN · LogReg · RF · XGBoost"]
    CV --> FIT["Fit on train,<br/>evaluate on held-out test"]
    FIT --> SHAP["SHAP summary"]
    FIT --> ART[["Artifacts + metadata.json"]]
    FIT --> REP["Figures, metrics.json,<br/>model_comparison.csv"]
```
