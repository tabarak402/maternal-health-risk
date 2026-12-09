/// Plain data classes mirroring the API's JSON schemas.
library;

enum RiskLevel {
  low,
  mid,
  high;

  static RiskLevel parse(String value) =>
      RiskLevel.values.firstWhere((r) => r.name == value);
}

class User {
  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.birthDate,
    required this.pregnancyStart,
    required this.age,
    required this.pregnancyWeek,
  });

  final int id;
  final String fullName;
  final String email;
  final DateTime birthDate;
  final DateTime? pregnancyStart;
  final int age;
  final int? pregnancyWeek;

  factory User.fromJson(Map<String, dynamic> j) => User(
    id: j['id'] as int,
    fullName: j['full_name'] as String,
    email: j['email'] as String,
    birthDate: DateTime.parse(j['birth_date'] as String),
    pregnancyStart: j['pregnancy_start'] == null
        ? null
        : DateTime.parse(j['pregnancy_start'] as String),
    age: j['age'] as int,
    pregnancyWeek: j['pregnancy_week'] as int?,
  );
}

class Contribution {
  const Contribution(this.feature, this.value, this.contribution);

  final String feature;
  final double value;
  final double contribution;

  factory Contribution.fromJson(Map<String, dynamic> j) => Contribution(
    j['feature'] as String,
    (j['value'] as num).toDouble(),
    (j['contribution'] as num).toDouble(),
  );
}

class RiskAlert {
  const RiskAlert(this.code, this.severity);

  final String code;
  final String severity;

  bool get isCritical => severity == 'critical';

  factory RiskAlert.fromJson(Map<String, dynamic> j) =>
      RiskAlert(j['code'] as String, j['severity'] as String);
}

class Prediction {
  const Prediction({
    required this.riskLevel,
    required this.probLow,
    required this.probMid,
    required this.probHigh,
    required this.explanation,
    required this.alerts,
    required this.modelName,
    required this.modelVersion,
  });

  final RiskLevel riskLevel;
  final double probLow;
  final double probMid;
  final double probHigh;
  final List<Contribution> explanation;
  final List<RiskAlert> alerts;
  final String modelName;
  final String modelVersion;

  double probOf(RiskLevel r) => switch (r) {
    RiskLevel.low => probLow,
    RiskLevel.mid => probMid,
    RiskLevel.high => probHigh,
  };

  factory Prediction.fromJson(Map<String, dynamic> j) {
    final p = j['probabilities'] as Map<String, dynamic>;
    final model = j['model'] as Map<String, dynamic>;
    return Prediction(
      riskLevel: RiskLevel.parse(j['risk_level'] as String),
      probLow: (p['low'] as num).toDouble(),
      probMid: (p['mid'] as num).toDouble(),
      probHigh: (p['high'] as num).toDouble(),
      explanation: ((j['explanation'] as List?) ?? const [])
          .map((e) => Contribution.fromJson(e as Map<String, dynamic>))
          .toList(),
      alerts: (j['alerts'] as List)
          .map((e) => RiskAlert.fromJson(e as Map<String, dynamic>))
          .toList(),
      modelName: model['name'] as String,
      modelVersion: model['version'] as String,
    );
  }
}

class Measurement {
  const Measurement({
    required this.id,
    required this.measuredAt,
    required this.systolic,
    required this.diastolic,
    required this.bloodSugarMmol,
    required this.bodyTempC,
    required this.heartRate,
    required this.age,
    required this.source,
    required this.prediction,
  });

  final int id;
  final DateTime measuredAt;
  final int systolic;
  final int diastolic;
  final double bloodSugarMmol;
  final double bodyTempC;
  final int heartRate;
  final int age;
  final String source;
  final Prediction? prediction;

  factory Measurement.fromJson(Map<String, dynamic> j) => Measurement(
    id: j['id'] as int,
    measuredAt: DateTime.parse(j['measured_at'] as String).toLocal(),
    systolic: j['systolic_bp'] as int,
    diastolic: j['diastolic_bp'] as int,
    bloodSugarMmol: (j['blood_sugar_mmol'] as num).toDouble(),
    bodyTempC: (j['body_temp_c'] as num).toDouble(),
    heartRate: j['heart_rate'] as int,
    age: j['age_at_measurement'] as int,
    source: j['source'] as String,
    prediction: j['prediction'] == null
        ? null
        : Prediction.fromJson(j['prediction'] as Map<String, dynamic>),
  );
}

class MeasurementPage {
  const MeasurementPage(this.items, this.total);

  final List<Measurement> items;
  final int total;

  factory MeasurementPage.fromJson(Map<String, dynamic> j) => MeasurementPage(
    (j['items'] as List)
        .map((e) => Measurement.fromJson(e as Map<String, dynamic>))
        .toList(),
    j['total'] as int,
  );
}

class StatsPoint {
  const StatsPoint(
    this.measuredAt,
    this.systolic,
    this.diastolic,
    this.riskLevel,
    this.probHigh,
  );

  final DateTime measuredAt;
  final int systolic;
  final int diastolic;
  final RiskLevel? riskLevel;
  final double? probHigh;

  factory StatsPoint.fromJson(Map<String, dynamic> j) => StatsPoint(
    DateTime.parse(j['measured_at'] as String).toLocal(),
    j['systolic_bp'] as int,
    j['diastolic_bp'] as int,
    j['risk_level'] == null ? null : RiskLevel.parse(j['risk_level'] as String),
    (j['prob_high'] as num?)?.toDouble(),
  );
}

class Stats {
  const Stats(this.days, this.count, this.byRisk, this.latestRisk, this.points);

  final int days;
  final int count;
  final Map<String, int> byRisk;
  final RiskLevel? latestRisk;
  final List<StatsPoint> points;

  factory Stats.fromJson(Map<String, dynamic> j) => Stats(
    j['days'] as int,
    j['count'] as int,
    (j['by_risk'] as Map<String, dynamic>).map((k, v) => MapEntry(k, v as int)),
    j['latest_risk'] == null
        ? null
        : RiskLevel.parse(j['latest_risk'] as String),
    (j['points'] as List)
        .map((e) => StatsPoint.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

class ImportResult {
  const ImportResult(this.imported, this.errors);

  final int imported;
  final List<String> errors;

  factory ImportResult.fromJson(Map<String, dynamic> j) =>
      ImportResult(j['imported'] as int, (j['errors'] as List).cast<String>());
}

/// Input for POST /measurements. Units are chosen by the user.
class NewMeasurement {
  const NewMeasurement({
    required this.systolic,
    required this.diastolic,
    required this.bloodSugar,
    required this.sugarUnit,
    required this.bodyTemp,
    required this.tempUnit,
    required this.heartRate,
  });

  final int systolic;
  final int diastolic;
  final double bloodSugar;
  final String sugarUnit; // 'mmol/L' | 'mg/dL'
  final double bodyTemp;
  final String tempUnit; // 'C' | 'F'
  final int heartRate;

  Map<String, dynamic> toJson() => {
    'systolic_bp': systolic,
    'diastolic_bp': diastolic,
    'blood_sugar': bloodSugar,
    'blood_sugar_unit': sugarUnit,
    'body_temp': bodyTemp,
    'body_temp_unit': tempUnit,
    'heart_rate': heartRate,
  };
}
