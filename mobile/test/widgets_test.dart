import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maternal_risk/core/providers.dart';
import 'package:maternal_risk/data/models.dart';
import 'package:maternal_risk/features/auth/login_screen.dart';
import 'package:maternal_risk/features/measurement/new_measurement_screen.dart';
import 'package:maternal_risk/features/measurement/result_screen.dart';
import 'package:maternal_risk/shared/widgets.dart';

import 'helpers.dart';

void main() {
  testWidgets('RiskBadge is localised', (tester) async {
    await tester.pumpWidget(wrap(const RiskBadge(RiskLevel.high)));
    expect(find.text('High risk'), findsOneWidget);
    await tester.pumpWidget(
      wrap(const RiskBadge(RiskLevel.high), locale: const Locale('tr')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Yüksek risk'), findsOneWidget);
  });

  testWidgets('Result screen shows risk, alerts, probabilities and SHAP', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      wrap(
        const ResultScreen(id: 1),
        overrides: [
          measurementProvider(1)
              .overrideWith((ref) async => sampleMeasurement()),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('riskLevel')), findsOneWidget);
    expect(find.textContaining('140/90'), findsOneWidget);
    expect(find.textContaining('two measurements in a row'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('Why this result?'), findsOneWidget);
    expect(find.text('raises'), findsNWidgets(2));
    expect(find.text('lowers'), findsOneWidget);
  });

  testWidgets('Login form validates before calling the API', (tester) async {
    await tester.pumpWidget(wrap(const LoginScreen()));
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Required'), findsNWidgets(2));
    await tester.enterText(find.byKey(const Key('email')), 'not-an-email');
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Enter a valid email'), findsOneWidget);
  });

  testWidgets('Measurement form rejects impossible values', (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap(const NewMeasurementScreen()));
    await tester.enterText(find.byKey(const Key('systolic')), '120');
    await tester.enterText(find.byKey(const Key('diastolic')), '130');
    await tester.enterText(find.byKey(const Key('sugar')), '6.5');
    await tester.enterText(find.byKey(const Key('temp')), '45');
    await tester.enterText(find.byKey(const Key('heartRate')), '75');
    await tester.tap(find.byKey(const Key('assess')));
    await tester.pump();
    expect(find.text('Must be lower than systolic'), findsOneWidget);
    expect(find.text('Must be between 35 and 41.5'), findsOneWidget);
  });
}
