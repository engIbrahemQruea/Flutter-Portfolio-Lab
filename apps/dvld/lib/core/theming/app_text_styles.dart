import 'package:dvld/core/theming/app_colors.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTextStyles {
  static const String fontFamily =
      'Cairo'; // عدّله حسب الخط المعتمد في pubspec.yaml

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static TextStyle displayLarge(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: scheme.onSurface,
    );
  }

  static TextStyle headlineLarge(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: scheme.onSurface,
    );
  }

  static TextStyle headlineMedium(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: scheme.onSurface,
    );
  }

  static TextStyle titleLarge(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    );
  }

  static TextStyle titleMedium(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    );
  }

  static TextStyle titleSmall(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: scheme.onSurface,
    );
  }

  static TextStyle bodyLarge(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    );
  }

  static TextStyle bodyMedium(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: scheme.onSurface,
    );
  }

  static TextStyle bodyRegular(BuildContext context) {
    final isDark = _isDark(context);
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: isDark
          ? AppColors.darkTextSecondary
          : AppColors.lightTextSecondary,
    );
  }

  static TextStyle labelMedium(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    );
  }

  static TextStyle bodySmall(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: scheme.onSurface,
    );
  }

  static TextStyle labelLarge(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    );
  }

  static TextStyle labelSmall(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: scheme.onSurface,
    );
  }

  static TextStyle caption(BuildContext context) {
    final isDark = _isDark(context);
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: isDark ? AppColors.darkTextHint : AppColors.lightTextHint,
    );
  }

  static TextStyle button(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: scheme.onPrimary,
    );
  }
}
