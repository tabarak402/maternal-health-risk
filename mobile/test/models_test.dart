import 'package:flutter_test/flutter_test.dart';
import 'package:maternal_risk/data/models.dart';

import 'helpers.dart';

void main() {
  test('Measurement parses the API payload', () {
    final m = sampleMeasurement();
    expect(m.systolic, 150);
    expect(m.prediction!.riskLevel, RiskLevel.high);
    expect(m.prediction!.probOf(RiskLevel.high), 0.80);
    expect(m.prediction!.explanation.first.feature, 'blood_sugar');
    expect(m.prediction!.alerts.last.isCritical, isTrue);
  });

  test('NewMeasurement serialises with units', () {
    const n = NewMeasurement(
      systolic: 120,
      diastolic: 80,
      bloodSugar: 99,
      sugarUnit: 'mg/dL',
      bodyTemp: 98.6,
      tempUnit: 'F',
      heartRate: 70,
    );
    expect(n.toJson(), {
      'systolic_bp': 120,
      'diastolic_bp': 80,
      'blood_sugar': 99.0,
      'blood_sugar_unit': 'mg/dL',
      'body_temp': 98.6,
      'body_temp_unit': 'F',
      'heart_rate': 70,
    });
  });

  test('Stats parses risk counts', () {
    final s = Stats.fromJson({
      'days': 30,
      'count': 2,
      'by_risk': {'low': 1, 'mid': 0, 'high': 1},
      'latest_risk': 'high',
      'points': [
        {
          'measured_at': '2026-11-01T10:00:00Z',
          'systolic_bp': 120,
          'diastolic_bp': 80,
          'blood_sugar_mmol': 6.5,
          'body_temp_c': 36.8,
          'heart_rate': 70,
          'risk_level': 'low',
          'prob_high': 0.1,
        },
      ],
    });
    expect(s.latestRisk, RiskLevel.high);
    expect(s.points.single.riskLevel, RiskLevel.low);
  });
}
