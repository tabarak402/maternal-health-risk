# Mobile app (Flutter)

Android, iOS and web client for the Maternal Health Risk API.

```
lib/
├── core/       config (API_URL), Dio client, secure storage, Riverpod providers, router, theme
├── data/       JSON models and repositories
├── features/   auth · dashboard · measurement (form + result) · history · trends · profile
├── shared/     risk badge, probability bars, SHAP contribution chart, alerts, date field
└── l10n/       English and Turkish strings (ARB)
```

```bash
flutter pub get
flutter run --dart-define=API_URL=http://localhost:8000
flutter analyze && flutter test
```

Without `API_URL`, the Android emulator uses `http://10.0.2.2:8000` and every other platform uses `http://localhost:8000`.
