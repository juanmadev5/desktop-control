import 'package:material_ui/material_ui.dart';

abstract final class AppSpacing {
  static const double extraSmall = 4;
  static const double small = 8;
  static const double medium = 16;
  static const double large = 24;
}

abstract final class AppSizes {
  static const double maxContentWidth = 560;
  static const double qrCode = 280;
  static const double scannerHeight = 320;
  static const double cornerRadius = 16;
  static const double pointerButtonHeight = 72;
  static const double scrollWheelWidth = 64;
  static const double playbackIcon = 36;
  static const double keyHeight = 48;
  static const double actionButtonHeight = 56;
  static const double keyCornerRadius = 12;
}

abstract final class AppColors {
  static const Color seed = Color(0xFF2E6BE6);
  static const Color qrForeground = Color(0xFF000000);
  static const Color qrBackground = Color(0xFFFFFFFF);
}

abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: brightness,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}
