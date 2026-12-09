import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension RiskText on AppLocalizations {
  String risk(RiskLevel r) => switch (r) {
    RiskLevel.low => riskLow,
    RiskLevel.mid => riskMid,
    RiskLevel.high => riskHigh,
  };

  String feature(String key) => switch (key) {
    'age' => age,
    'systolic_bp' => systolic,
    'diastolic_bp' => diastolic,
    'blood_sugar' => bloodSugar,
    'body_temp' => bodyTemp,
    'heart_rate' => heartRate,
    _ => key,
  };

  String featureUnit(String key) => switch (key) {
    'systolic_bp' || 'diastolic_bp' => 'mmHg',
    'blood_sugar' => 'mmol/L',
    'body_temp' => '°C',
    'heart_rate' => bpmUnit,
    _ => '',
  };

  String alert(String code) => switch (code) {
    'hypertension' => alert_hypertension,
    'severe_hypertension' => alert_severe_hypertension,
    'fever' => alert_fever,
    'tachycardia' => alert_tachycardia,
    'bradycardia' => alert_bradycardia,
    'high_blood_sugar' => alert_high_blood_sugar,
    'high_risk' => alert_high_risk,
    'repeated_high_risk' => alert_repeated_high_risk,
    _ => code,
  };
}
