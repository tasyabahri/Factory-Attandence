import 'package:flutter/material.dart';

/// Centralized color palette for Factory Attendance.
///
/// All colors are defined here so that updating the brand palette requires
/// changes only in this file. Use [AppColors] constants throughout the app —
/// never hard-code hex values in widgets.
abstract final class AppColors {
  // ── Primary Brand ─────────────────────────────────────────────────────────
  /// Deep navy – primary brand color used for primary buttons, AppBar, etc.
  static const Color primary = Color(0xFF1A237E);
  static const Color primaryDark = Color(0xFF0D1466);
  static const Color primaryLight = Color(0xFF3949AB);

  // ── Accent ────────────────────────────────────────────────────────────────
  /// Vivid amber – accent for CTAs, badges, icons
  static const Color accent = Color(0xFFFFC107);
  static const Color accentDark = Color(0xFFFF8F00);

  // ── Semantic ──────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF00C853);
  static const Color warning = Color(0xFFFFAB00);
  static const Color error = Color(0xFFD32F2F);
  static const Color info = Color(0xFF0288D1);

  // ── Attendance Status ─────────────────────────────────────────────────────
  static const Color present = Color(0xFF00C853);
  static const Color late = Color(0xFFFFAB00);
  static const Color absent = Color(0xFFD32F2F);
  static const Color halfDay = Color(0xFF0288D1);
  static const Color leave = Color(0xFF7B1FA2);

  // ── Background & Surface ──────────────────────────────────────────────────
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardSurface = Color(0xFFFFFFFF);

  // ── Dark Theme ────────────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0D0F1A);
  static const Color darkSurface = Color(0xFF1A1C2E);
  static const Color darkCard = Color(0xFF242640);

  // ── Text ──────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1A1C2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textDisabled = Color(0xFFBDBDBD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnDark = Color(0xFFE8EAF6);

  // ── Border / Divider ──────────────────────────────────────────────────────
  static const Color border = Color(0xFFE0E4EA);
  static const Color divider = Color(0xFFEEEEEE);

  // ── Gradient helpers ──────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryLight, primaryDark],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD54F), accentDark],
  );

  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [darkSurface, darkBackground],
  );
}
