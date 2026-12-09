// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pregnancy Risk';

  @override
  String get login => 'Sign in';

  @override
  String get register => 'Create account';

  @override
  String get noAccount => 'No account yet? Create one';

  @override
  String get haveAccount => 'Already have an account? Sign in';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get fullName => 'Full name';

  @override
  String get birthDate => 'Date of birth';

  @override
  String get pregnancyStart => 'First day of last period';

  @override
  String get optional => 'optional';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get required => 'Required';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get passwordTooShort => 'At least 8 characters';

  @override
  String get welcomeTagline =>
      'Track your vital signs and understand your pregnancy risk.';

  @override
  String get tabHome => 'Home';

  @override
  String get tabHistory => 'History';

  @override
  String get tabTrends => 'Trends';

  @override
  String get tabProfile => 'Profile';

  @override
  String hello(Object name) {
    return 'Hello, $name';
  }

  @override
  String pregnancyWeek(Object week) {
    return 'Week $week of pregnancy';
  }

  @override
  String get noPregnancyDate =>
      'Add your pregnancy date in Profile to see your week';

  @override
  String get latestAssessment => 'Latest assessment';

  @override
  String get noMeasurements => 'No measurements yet';

  @override
  String get noMeasurementsHint =>
      'Add your first measurement to get a risk assessment.';

  @override
  String get newMeasurement => 'New measurement';

  @override
  String get last30Days => 'Last 30 days';

  @override
  String measurementsCount(Object count) {
    return '$count measurements';
  }

  @override
  String get systolic => 'Systolic BP';

  @override
  String get diastolic => 'Diastolic BP';

  @override
  String get bloodSugar => 'Blood sugar';

  @override
  String get bodyTemp => 'Body temperature';

  @override
  String get heartRate => 'Heart rate';

  @override
  String get age => 'Age';

  @override
  String get bpmUnit => 'bpm';

  @override
  String rangeError(Object min, Object max) {
    return 'Must be between $min and $max';
  }

  @override
  String get diastolicLower => 'Must be lower than systolic';

  @override
  String get assess => 'Assess risk';

  @override
  String get result => 'Result';

  @override
  String get riskLow => 'Low risk';

  @override
  String get riskMid => 'Medium risk';

  @override
  String get riskHigh => 'High risk';

  @override
  String get probabilities => 'Model confidence';

  @override
  String get whyTitle => 'Why this result?';

  @override
  String whySubtitle(Object risk) {
    return 'How much each value pushed the prediction towards \"$risk\" (SHAP).';
  }

  @override
  String get raises => 'raises';

  @override
  String get lowers => 'lowers';

  @override
  String get alerts => 'Alerts';

  @override
  String get alert_hypertension =>
      'Blood pressure is 140/90 mmHg or higher. Contact your doctor.';

  @override
  String get alert_severe_hypertension =>
      'Blood pressure is 160/110 mmHg or higher. Seek medical care today.';

  @override
  String get alert_fever => 'Fever (38 °C or higher).';

  @override
  String get alert_tachycardia => 'Heart rate is above 120 bpm.';

  @override
  String get alert_bradycardia => 'Heart rate is below 50 bpm.';

  @override
  String get alert_high_blood_sugar =>
      'Blood sugar is 11.1 mmol/L (200 mg/dL) or higher.';

  @override
  String get alert_high_risk =>
      'The model rates this measurement as high risk.';

  @override
  String get alert_repeated_high_risk =>
      'High risk in two measurements in a row. Please contact your doctor.';

  @override
  String get disclaimer =>
      'For information only. This is not a diagnosis; always consult your doctor or midwife.';

  @override
  String modelInfo(Object name, Object version) {
    return 'Model: $name v$version';
  }

  @override
  String get deleteTitle => 'Delete measurement?';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get deleted => 'Measurement deleted';

  @override
  String get bpChartTitle => 'Blood pressure';

  @override
  String get riskChartTitle => 'Probability of high risk';

  @override
  String get notEnoughData => 'Add at least two measurements to see trends.';

  @override
  String days(Object days) {
    return '$days days';
  }

  @override
  String get report => 'PDF report (last 30 days)';

  @override
  String get reportHint => 'Take it to your next check-up';

  @override
  String get importData => 'Import from CSV / Excel';

  @override
  String get importHint =>
      'Columns: systolic_bp, diastolic_bp, blood_sugar, body_temp, heart_rate';

  @override
  String importDone(Object count) {
    return '$count measurements imported';
  }

  @override
  String importErrors(Object count) {
    return '$count rows skipped';
  }

  @override
  String get language => 'Language';

  @override
  String get logout => 'Sign out';

  @override
  String get editPregnancy => 'Update pregnancy date';

  @override
  String get saved => 'Saved';

  @override
  String get retry => 'Try again';

  @override
  String get error => 'Something went wrong';

  @override
  String get about => 'About the model';

  @override
  String get aboutText =>
      'An artificial neural network trained on 451 unique records of the UCI Maternal Health Risk dataset. It is compared against logistic regression, random forest and XGBoost. Expect around 66% accuracy: use it as a tracking aid, not a diagnosis.';
}
