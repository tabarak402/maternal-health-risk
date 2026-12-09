import 'package:material_ui/material_ui.dart';

import '../data/models.dart';

class AppColors {
  static const seed = Color(0xFF2A9D8F);
  static const low = Color(0xFF2A9D8F);
  static const mid = Color(0xFFE9A23B);
  static const high = Color(0xFFE76F51);

  static Color risk(RiskLevel r) => switch (r) {
    RiskLevel.low => low,
    RiskLevel.mid => mid,
    RiskLevel.high => high,
  };
}

ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.seed,
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
    ),
  );
}
