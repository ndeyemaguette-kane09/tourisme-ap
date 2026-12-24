import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'app_colors.dart';
import '../widgets/motion.dart';

class AppTheme {
  static const _text = "Instrument Sans";
  static const _condensed = "Instrument Sans Condensed";

  static const radius = 10.0;
  static final corners = BorderRadius.circular(radius);

  static TextStyle display({double size = 28, FontWeight weight = FontWeight.w700, Color color = AppColors.ink}) {
    return TextStyle(
      fontFamily: _condensed,
      fontSize: size,
      fontWeight: weight.value >= 700 ? FontWeight.w700 : FontWeight.w600,
      color: color,
      letterSpacing: size >= 28 ? -0.4 : 0,
      height: size >= 28 ? 1.0 : 1.12,
    );
  }

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: _text,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.ocean,
        primary: AppColors.ocean,
        secondary: AppColors.laterite,
        surface: AppColors.background,
        onSurface: AppColors.ink,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );
    final shape = RoundedRectangleBorder(borderRadius: corners);
    OutlineInputBorder outline(Color color, double width) =>
        OutlineInputBorder(borderRadius: corners, borderSide: BorderSide(color: color, width: width));

    return base.copyWith(
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SoftPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: SoftPageTransitionsBuilder(),
          TargetPlatform.windows: SoftPageTransitionsBuilder(),
          TargetPlatform.linux: SoftPageTransitionsBuilder(),
        },
      ),
      textTheme: base.textTheme.apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: display(size: 24),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.ocean,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.chip,
          disabledForegroundColor: AppColors.muted,
          minimumSize: const Size(0, 54),
          elevation: 0,
          textStyle: const TextStyle(fontFamily: _text, fontWeight: FontWeight.w600, fontSize: 16),
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          minimumSize: const Size(0, 50),
          side: const BorderSide(color: AppColors.ink, width: 1.2),
          textStyle: const TextStyle(fontFamily: _text, fontWeight: FontWeight.w600, fontSize: 15),
          shape: shape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.ocean,
          textStyle: const TextStyle(fontFamily: _text, fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.field,
        hintStyle: const TextStyle(color: AppColors.muted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: outline(AppColors.line, 1),
        enabledBorder: outline(AppColors.line, 1),
        focusedBorder: outline(AppColors.ocean, 2),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.field,
        selectedColor: AppColors.ocean,
        labelStyle: const TextStyle(fontFamily: _text, fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.ink),
        secondaryLabelStyle: const TextStyle(fontFamily: _text, fontWeight: FontWeight.w600, fontSize: 14, color: Colors.white),
        showCheckmark: false,
        side: const BorderSide(color: AppColors.line),
        shape: shape,
      ),
      dialogTheme: DialogThemeData(backgroundColor: AppColors.field, shape: shape, titleTextStyle: display(size: 24)),
      datePickerTheme: DatePickerThemeData(backgroundColor: AppColors.field, shape: shape),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: const TextStyle(fontFamily: _text, color: Colors.white, fontSize: 15),
        shape: shape,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.laterite),
    );
  }
}
