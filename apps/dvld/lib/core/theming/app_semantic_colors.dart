import 'package:dvld/core/theming/app_colors.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  final Color success;
  final Color successBg;
  final Color warning;
  final Color warningBg;
  final Color error;
  final Color errorBg;
  final Color info;
  final Color infoBg;
  final Color surfaceAlt;
  final Color border;

  const AppSemanticColors({
    required this.success,
    required this.successBg,
    required this.warning,
    required this.warningBg,
    required this.error,
    required this.errorBg,
    required this.info,
    required this.infoBg,
    required this.surfaceAlt,
    required this.border,
  });

  static const light = AppSemanticColors(
    success: AppColors.successLight,
    successBg: AppColors.successBgLight,
    warning: AppColors.warningLight,
    warningBg: AppColors.warningBgLight,
    error: AppColors.errorLight,
    errorBg: AppColors.errorBgLight,
    info: AppColors.infoLight,
    infoBg: AppColors.infoBgLight,
    surfaceAlt: AppColors.lightSurfaceAlt,
    border: AppColors.lightBorder,
  );

  static const dark = AppSemanticColors(
    success: AppColors.successDark,
    successBg: AppColors.successBgDark,
    warning: AppColors.warningDark,
    warningBg: AppColors.warningBgDark,
    error: AppColors.errorDark,
    errorBg: AppColors.errorBgDark,
    info: AppColors.infoDark,
    infoBg: AppColors.infoBgDark,
    surfaceAlt: AppColors.darkSurfaceAlt,
    border: AppColors.darkBorder,
  );

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? successBg,
    Color? warning,
    Color? warningBg,
    Color? error,
    Color? errorBg,
    Color? info,
    Color? infoBg,
    Color? surfaceAlt,
    Color? border,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      successBg: successBg ?? this.successBg,
      warning: warning ?? this.warning,
      warningBg: warningBg ?? this.warningBg,
      error: error ?? this.error,
      errorBg: errorBg ?? this.errorBg,
      info: info ?? this.info,
      infoBg: infoBg ?? this.infoBg,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      border: border ?? this.border,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorBg: Color.lerp(errorBg, other.errorBg, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoBg: Color.lerp(infoBg, other.infoBg, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}
