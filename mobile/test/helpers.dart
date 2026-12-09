import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maternal_risk/app.dart';
import 'package:maternal_risk/data/models.dart';
import 'package:maternal_risk/l10n/app_localizations.dart';

Widget wrap(
  Widget child, {
  Locale locale = const Locale('en'),
  List overrides = const [],
}) => ProviderScope(
  overrides: [...overrides],
  child: MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: appLocalizationsDelegates,
    home: Scaffold(body: child),
  ),
);

Map<String, dynamic> measurementJson({String risk = 'high', int id = 1}) => {
  'id': id,
  'measured_at': '2026-11-20T09:30:00Z',
  'systolic_bp': 150,
  'diastolic_bp': 95,
  'blood_sugar_mmol': 11.5,
  'body_temp_c': 38.4,
  'heart_rate': 92,
  'age_at_measurement': 31,
  'source': 'manual',
  'prediction': {
    'risk_level': risk,
    'probabilities': {'low': 0.05, 'mid': 0.15, 'high': 0.80},
    'explanation': [
      {'feature': 'blood_sugar', 'value': 11.5, 'contribution': 0.31},
      {'feature': 'systolic_bp', 'value': 150, 'contribution': 0.12},
      {'feature': 'age', 'value': 31, 'contribution': -0.02},
    ],
    'alerts': [
      {'code': 'hypertension', 'severity': 'warning'},
      {'code': 'repeated_high_risk', 'severity': 'critical'},
    ],
    'model': {'name': 'ann', 'version': '1.0.0'},
  },
};

Measurement sampleMeasurement({String risk = 'high'}) =>
    Measurement.fromJson(measurementJson(risk: risk));
