import 'package:flutter/material.dart';

/// Centralized color palette for the entire application
class AppColors {
  // Prevent instantiation
  AppColors._();

  // ============ Primary Colors ============
  static const Color primary = Color(0xFF0f3460);
  static const Color primaryLight = Color(0xFF1a1a2e);
  static const Color primaryDark = Color(0xFF0d2540);

  // ============ Secondary/Accent Colors ============
  static const Color accent = Color(0xFF00d2ff);
  static const Color accentLight = Color(0xFF3a7bd5);
  static const Color accentDark = Color(0xFF0099cc);

  // ============ Success Colors ============
  static const Color success = Color(0xFF4CAF50);
  static const Color successLight = Color(0xFF81C784);
  static const Color successDark = Color(0xFF388E3C);

  // ============ Warning Colors ============
  static const Color warning = Color(0xFFFF9800);
  static const Color warningLight = Color(0xFFFFB74D);
  static const Color warningDark = Color(0xFFE65100);

  // ============ Error/Danger Colors ============
  static const Color error = Color(0xFFE53935);
  static const Color errorLight = Color(0xFFEF5350);
  static const Color errorDark = Color(0xFFC62828);

  // ============ Neutral/Gray Colors ============
  static const Color neutral100 = Color(0xFFFFFFFF);
  static const Color neutral90 = Color(0xFFF8F9FF);
  static const Color neutral80 = Color(0xFFF0F0F0);
  static const Color neutral70 = Color(0xFFE8E8E8);
  static const Color neutral60 = Color(0xFFD0D0D0);
  static const Color neutral50 = Color(0xFFB0B0B0);
  static const Color neutral40 = Color(0xFF808080);
  static const Color neutral30 = Color(0xFF606060);
  static const Color neutral20 = Color(0xFF404040);
  static const Color neutral10 = Color(0xFF202020);
  static const Color neutral0 = Color(0xFF000000);

  // ============ Gradient Colors ============
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1a1a2e),
      Color(0xFF16213e),
      Color(0xFF0f3460),
    ],
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [
      Color(0xFF00d2ff),
      Color(0xFF3a7bd5),
    ],
  );

  static const LinearGradient statsGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0f3460),
      Color(0xFF1a1a2e),
    ],
  );

  // ============ Semantic Colors ============
  static const Color background = neutral90;
  static const Color surface = neutral100;
  static const Color surfaceVariant = neutral80;
  static const Color onPrimary = neutral100;
  static const Color onSecondary = neutral100;
  static const Color onBackground = neutral10;
  static const Color onSurface = neutral20;
  static const Color divider = neutral70;

  // ============ Component Colors ============
  static const Color checkboxCompleted = success;
  static const Color checkboxUncompleted = neutral70;
  static const Color buttonDisabled = neutral60;
  static const Color buttonEnabled = primary;
  static const Color textPrimary = neutral10;
  static const Color textSecondary = neutral40;
  static const Color textTertiary = neutral50;
  static const Color textHint = neutral70;

  // ============ Opacity Colors ============
  static Color accentWithOpacity(double opacity) => accent.withOpacity(opacity);
  static Color primaryWithOpacity(double opacity) => primary.withOpacity(opacity);
  static Color errorWithOpacity(double opacity) => error.withOpacity(opacity);
  static Color successWithOpacity(double opacity) => success.withOpacity(opacity);
  static Color warningWithOpacity(double opacity) => warning.withOpacity(opacity);
  static Color neutralWithOpacity(double opacity) => neutral100.withOpacity(opacity);
}