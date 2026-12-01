import 'package:flutter/material.dart';

/// Paleta exacta del sistema visual DashPay.
abstract final class AppColors {
  /// Fondo principal.
  static const Color background = Color(0xFF0B0F17);

  /// Tarjetas / superficies.
  static const Color surface = Color(0xFF111827);

  /// Acento principal neón.
  static const Color neon = Color(0xFF1AFA5D);

  /// Alerta de fraude / error.
  static const Color danger = Color(0xFFEF4444);

  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF38BDF8);
  static const Color violet = Color(0xFFA78BFA);

  static const Color textPrimary = Color(0xFFF9FAFB);
  static const Color textSecondary = Color(0xFFD1D5DB);
  static const Color textMuted = Color(0xFF9CA3AF);

  static const Color glassTint = Color(0x14FFFFFF);
  static const Color glassBorder = Color(0x24FFFFFF);
  static const Color neonSoft = Color(0x1A1AFA5D);
  static const Color dangerSoft = Color(0x1AEF4444);

  static Color neonWith(double alpha) => neon.withValues(alpha: alpha);
  static Color dangerWith(double alpha) => danger.withValues(alpha: alpha);
  static Color whiteWith(double alpha) => Colors.white.withValues(alpha: alpha);
}
