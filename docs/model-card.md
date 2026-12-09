# Model card: maternal health risk ANN

| | |
| --- | --- |
| Model | Feed-forward neural network (Keras), 6 → 32 (ReLU, dropout 0.2) → 16 (ReLU) → 3 (softmax) |
| Version | 1.0.0 (`ml/artifacts/ann/metadata.json`) |
| Task | Classify pregnancy risk as low / mid / high from six vital signs |
| Training data | [UCI Maternal Health Risk](https://archive.ics.uci.edu/dataset/863/maternal+health+risk) (CC BY 4.0), collected with an IoT risk-monitoring system in rural Bangladesh |
| Inputs | Age (years), systolic and diastolic BP (mmHg), blood sugar (mmol/L), body temperature (°F), heart rate (bpm) |
| Output | Probability for each class; the app also shows SHAP contributions |
| Intended use | Educational project and personal tracking aid. **Not a medical device and not a diagnosis.** |

## Data preparation

- 1014 raw rows, of which **562 are exact duplicates**. Duplicates are removed before any split; otherwise the same record lands in both train and test folds.
- One row with a heart rate of 7 bpm is removed as a recording error.
- 451 unique rows remain: 233 low, 106 mid, 112 high.
- Stratified 80/20 split (360 train / 91 test), 5-fold stratified CV on the training part, balanced class weights.

## Why the scores are lower than many published notebooks

| Random Forest, 5-fold CV | Rows | Accuracy | Macro F1 |
| --- | --- | --- | --- |
| With duplicates | 1012 | 0.85 | 0.86 |
| Duplicates removed | 451 | 0.64 | 0.57 |

Most reported 85–95 % accuracies on this dataset come from evaluating on rows that also appear in the training set. The numbers below are on unseen records.

## Results (held-out test set, n = 91)

| Model | Accuracy | Macro F1 | High-risk recall | ROC AUC (OvR) |
| --- | --- | --- | --- | --- |
| **ANN (served)** | 0.66 | 0.62 | 0.78 | 0.79 |
| Logistic Regression | 0.60 | 0.58 | 0.61 | 0.79 |
| Random Forest | 0.71 | 0.62 | 0.87 | 0.79 |
| XGBoost | 0.66 | 0.56 | 0.70 | 0.79 |

Per class for the ANN: low F1 0.76, mid F1 0.33, high F1 0.77. With only 91 test rows, differences of a few points between models are within noise (see the CV standard deviations in `ml/reports/model_comparison.csv`).

The ANN is the default because the course is about neural networks; Random Forest has the best high-risk recall and can be served instead with `ACTIVE_MODEL=random_forest`.

## Explainability

Kernel SHAP with a 20-centroid k-means background. With six features it enumerates all 64 feature coalitions, so each explanation is exact and deterministic. Globally, blood sugar and body temperature push hardest towards "high risk", followed by heart rate and blood pressure (`ml/reports/figures/08_ann_shap_high_risk.png`).

## Limitations

- Small dataset from one region; the population, devices and labelling process differ from where the app may be used.
- "Mid risk" is hard to separate (recall ≈ 0.33). The app shows all three probabilities instead of only the label.
- Labels come from the original study, not from clinical outcomes.
- Gestational age, history, proteinuria and other key clinical factors are not inputs.
- Rule-based alerts (BP ≥ 140/90 or ≥ 160/110 mmHg, fever ≥ 38 °C, pulse > 120 or < 50 bpm, glucose ≥ 11.1 mmol/L, repeated high risk) run beside the model so that clearly abnormal values are flagged even if the model disagrees.
