import 'package:flutter_test/flutter_test.dart';
import 'package:maternal_risk/features/auth/validators.dart';
import 'package:maternal_risk/l10n/app_localizations_en.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('email', () {
    expect(validateEmail('', l10n), l10n.required);
    expect(validateEmail('nope', l10n), l10n.invalidEmail);
    expect(validateEmail('a@b.co', l10n), isNull);
  });

  test('password needs 8 characters', () {
    expect(validatePassword('short', l10n), l10n.passwordTooShort);
    expect(validatePassword('long-enough', l10n), isNull);
  });

  test('numeric ranges accept comma decimals', () {
    expect(validateIntRange('120', 70, 200, l10n), isNull);
    expect(
      validateIntRange('250', 70, 200, l10n),
      'Must be between 70 and 200',
    );
    expect(validateDoubleRange('36,8', 35, 41.5, l10n), isNull);
    expect(validateDoubleRange('x', 35, 41.5, l10n), l10n.required);
  });
}
