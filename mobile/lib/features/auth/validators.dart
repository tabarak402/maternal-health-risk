import '../../l10n/app_localizations.dart';

final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateEmail(String? v, AppLocalizations l10n) {
  if (v == null || v.trim().isEmpty) return l10n.required;
  return _emailRe.hasMatch(v.trim()) ? null : l10n.invalidEmail;
}

String? validatePassword(String? v, AppLocalizations l10n) {
  if (v == null || v.isEmpty) return l10n.required;
  return v.length < 8 ? l10n.passwordTooShort : null;
}

String? validateIntRange(String? v, int min, int max, AppLocalizations l10n) {
  final n = int.tryParse(v?.trim() ?? '');
  if (n == null) return l10n.required;
  return (n < min || n > max) ? l10n.rangeError('$min', '$max') : null;
}

String? validateDoubleRange(
  String? v,
  double min,
  double max,
  AppLocalizations l10n,
) {
  final n = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
  if (n == null) return l10n.required;
  return (n < min || n > max) ? l10n.rangeError(_fmt(min), _fmt(max)) : null;
}

String _fmt(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toString();
