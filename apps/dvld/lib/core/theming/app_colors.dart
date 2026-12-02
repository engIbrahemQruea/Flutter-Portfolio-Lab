import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF247CFF);
  static const Color primaryDark = Color(0xFF1558C0);
  static const Color primaryContainerLight = Color(0xFFF4F8FF);
  static const Color primaryContainerDark = Color(0xFF172554);

  // Light Surfaces & Borders
  static const Color lightBackground = Color(0xFFF7F9FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF2F4F8);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightDivider = Color(0xFFEDEDED);

  // Dark Surfaces & Borders
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkSurfaceAlt = Color(0xFF1E293B);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkDivider = Color(0xFF1F2937);

  // Light Text Colors
  static const Color lightTextPrimary = Color(0xFF1E293B);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightTextHint = Color(0xFF94A3B8);

  // Dark Text Colors
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextHint = Color(0xFF64748B);

  // Semantic Colors - Light (DVLD Statuses, Badges, Alerts)
  static const Color successLight = Color(0xFF16A34A);
  static const Color successBgLight = Color(0xFFDCFCE7);
  static const Color warningLight = Color(0xFFD97706);
  static const Color warningBgLight = Color(0xFFFEF3C7);
  static const Color errorLight = Color(0xFFDC2626);
  static const Color errorBgLight = Color(0xFFFEE2E2);
  static const Color infoLight = Color(0xFF0284C7);
  static const Color infoBgLight = Color(0xFFE0F2FE);

  // Semantic Colors - Dark
  static const Color successDark = Color(0xFF4ADE80);
  static const Color successBgDark = Color(0xFF052E16);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color warningBgDark = Color(0xFF451A03);
  static const Color errorDark = Color(0xFFF87171);
  static const Color errorBgDark = Color(0xFF450A0A);
  static const Color infoDark = Color(0xFF38BDF8);
  static const Color infoBgDark = Color(0xFF082F49);
}
