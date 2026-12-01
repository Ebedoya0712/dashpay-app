import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Escala tipográfica base. Se complementa con las extensiones
/// `textLg`, `textXl`, `fontBold`, etc. de `tailwind_extensions.dart`.
abstract final class AppTypography {
  static const String fontFamily = 'System';

  static const TextStyle xs = TextStyle(fontSize: 12, height: 1.4);
  static const TextStyle sm = TextStyle(fontSize: 13, height: 1.45);
  static const TextStyle base = TextStyle(fontSize: 14, height: 1.5);
  static const TextStyle lg = TextStyle(fontSize: 16, height: 1.5);
  static const TextStyle xl = TextStyle(fontSize: 18, height: 1.4);
  static const TextStyle twoXl = TextStyle(fontSize: 24, height: 1.25);
  static const TextStyle threeXl = TextStyle(fontSize: 32, height: 1.15);
  static const TextStyle fourXl = TextStyle(fontSize: 44, height: 1.05);

  static TextTheme get textTheme => TextTheme(
        displayLarge: fourXl.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1.5),
        displayMedium: threeXl.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1),
        headlineMedium: twoXl.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5),
        titleLarge: xl.copyWith(fontWeight: FontWeight.w700),
        titleMedium: lg.copyWith(fontWeight: FontWeight.w600),
        bodyLarge: base.copyWith(color: AppColors.textPrimary),
        bodyMedium: base.copyWith(color: AppColors.textSecondary),
        bodySmall: sm.copyWith(color: AppColors.textMuted),
        labelLarge: sm.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.4),
      );
}
