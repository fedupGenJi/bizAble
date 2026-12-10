import 'package:flutter/material.dart';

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
  static ThemeData light() {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: BizAbleColors.teal,
          brightness: Brightness.light,
        ).copyWith(
          primary: BizAbleColors.teal,
          onPrimary: Colors.white,
          secondary: BizAbleColors.yellow,
          onSecondary: BizAbleColors.text,
          surface: BizAbleColors.background,
          onSurface: BizAbleColors.text,
          error: BizAbleColors.error,
          onError: Colors.white,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: BizAbleColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: BizAbleColors.background,
        foregroundColor: BizAbleColors.text,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        height: 88,
        backgroundColor: BizAbleColors.background,
        indicatorColor: BizAbleColors.tealSurface,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
          borderSide: const BorderSide(color: Color(0xFFB8C8C8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
          borderSide: const BorderSide(color: BizAbleColors.teal, width: 2),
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
