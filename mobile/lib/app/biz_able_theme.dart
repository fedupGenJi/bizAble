import 'package:material_ui/material_ui.dart';

abstract final class BizAbleColors {
  static const teal = Color(0xFF075B63);
  static const blue = Color(0xFFDCEAF7);
  static const yellow = Color(0xFFF4C95D);
  static const background = Color(0xFFF8FAFC);
  static const text = Color(0xFF172B3A);
  static const success = Color(0xFF246B45);
  static const error = Color(0xFFB42318);
  static const muted = Color(0xFF506373);
  static const tealSurface = Color(0xFFE8F2F0);
}

abstract final class BizAbleSpacing {
  static const unit = 8.0;
  static const page = 24.0;
  static const cardRadius = 16.0;
  static const minControlHeight = 48.0;
}

abstract final class BizAbleTheme {
  static ThemeData light({bool highContrast = false}) {
    final foreground = highContrast
        ? const Color(0xFF000000)
        : BizAbleColors.text;
    final primary = highContrast ? const Color(0xFF00383D) : BizAbleColors.teal;
    final pageBackground = highContrast
        ? Colors.white
        : BizAbleColors.background;
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: primary,
          onPrimary: Colors.white,
          secondary: BizAbleColors.yellow,
          onSecondary: BizAbleColors.text,
          surface: pageBackground,
          onSurface: foreground,
          onSurfaceVariant: foreground,
          error: BizAbleColors.error,
          onError: Colors.white,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: pageBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: pageBackground,
        foregroundColor: foreground,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 88,
        backgroundColor: pageBackground,
        indicatorColor: highContrast
            ? const Color(0xFFCDEFEA)
            : BizAbleColors.tealSurface,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: pageBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
          borderSide: BorderSide(
            color: highContrast ? Colors.black : const Color(0xFF667778),
            width: highContrast ? 1.5 : 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
          borderSide: BorderSide(color: primary, width: highContrast ? 3 : 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
