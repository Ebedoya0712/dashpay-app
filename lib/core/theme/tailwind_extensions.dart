import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Constantes tipo Tailwind (en px lógicos). Dart no permite guiones en
/// identificadores, así que `p-4` se escribe `context.p4`/`widget.p4`.
abstract final class Tw {
  static const double space0 = 0;
  static const double space1 = 4;
  static const double space2 = 8;
  static const double space3 = 12;
  static const double space4 = 16;
  static const double space5 = 20;
  static const double space6 = 24;
  static const double space8 = 32;
  static const double space10 = 40;
  static const double space12 = 48;
  static const double space16 = 64;

  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 20;
  static const double radius2xl = 24;
  static const double radiusFull = 999;
}

extension TailwindSpacingX on Widget {
  Widget p(double value) =>
      Padding(padding: EdgeInsets.all(value), child: this);
  Widget px(double value) => Padding(
        padding: EdgeInsets.symmetric(horizontal: value), child: this,
      );
  Widget py(double value) => Padding(
        padding: EdgeInsets.symmetric(vertical: value), child: this,
      );
  Widget pt(double value) =>
      Padding(padding: EdgeInsets.only(top: value), child: this);
  Widget pb(double value) =>
      Padding(padding: EdgeInsets.only(bottom: value), child: this);
  Widget mt(double value) =>
      Padding(padding: EdgeInsets.only(top: value), child: this);
  Widget mb(double value) =>
      Padding(padding: EdgeInsets.only(bottom: value), child: this);

  Widget get p0 => p(Tw.space0);
  Widget get p1 => p(Tw.space1);
  Widget get p2 => p(Tw.space2);
  Widget get p3 => p(Tw.space3);
  Widget get p4 => p(Tw.space4);
  Widget get p5 => p(Tw.space5);
  Widget get p6 => p(Tw.space6);
  Widget get px4 => px(Tw.space4);
  Widget get px6 => px(Tw.space6);
  Widget get py2 => py(Tw.space2);
  Widget get py3 => py(Tw.space3);
  Widget get py4 => py(Tw.space4);
  Widget get pt4 => pt(Tw.space4);
  Widget get pb4 => pb(Tw.space4);

  Widget rounded(double radius) => ClipRRect(
        borderRadius: BorderRadius.circular(radius), child: this,
      );
  Widget get roundedMd => rounded(Tw.radiusMd);
  Widget get roundedLg => rounded(Tw.radiusLg);
  Widget get roundedXl => rounded(Tw.radiusXl);
  Widget get rounded2xl => rounded(Tw.radius2xl);
  Widget get roundedFull => rounded(Tw.radiusFull);

  Widget get fullWidth => SizedBox(width: double.infinity, child: this);
  Widget get center => Center(child: this);
  Widget expanded([int flex = 1]) => Expanded(flex: flex, child: this);
}

extension TailwindTextX on BuildContext {
  TextStyle get textXs =>
      AppTypography.xs.copyWith(color: AppColors.textMuted);
  TextStyle get textSm =>
      AppTypography.sm.copyWith(color: AppColors.textSecondary);
  TextStyle get textBase =>
      AppTypography.base.copyWith(color: AppColors.textPrimary);
  TextStyle get textLg =>
      AppTypography.lg.copyWith(color: AppColors.textPrimary);
  TextStyle get textXl =>
      AppTypography.xl.copyWith(color: AppColors.textPrimary);
  TextStyle get text2xl =>
      AppTypography.twoXl.copyWith(color: AppColors.textPrimary);
  TextStyle get text3xl =>
      AppTypography.threeXl.copyWith(color: AppColors.textPrimary);
}

extension TailwindFontX on TextStyle {
  TextStyle get fontLight => copyWith(fontWeight: FontWeight.w300);
  TextStyle get fontNormal => copyWith(fontWeight: FontWeight.w400);
  TextStyle get fontMedium => copyWith(fontWeight: FontWeight.w500);
  TextStyle get fontSemibold => copyWith(fontWeight: FontWeight.w600);
  TextStyle get fontBold => copyWith(fontWeight: FontWeight.w700);
  TextStyle get fontBlack => copyWith(fontWeight: FontWeight.w800);
  TextStyle get textNeon => copyWith(color: AppColors.neon);
  TextStyle get textDanger => copyWith(color: AppColors.danger);
  TextStyle get textMuted => copyWith(color: AppColors.textMuted);
}

/// `16.h` y `16.w` como atajos de espaciado.
extension TailwindNumericX on num {
  SizedBox get h => SizedBox(height: toDouble());
  SizedBox get w => SizedBox(width: toDouble());
}
