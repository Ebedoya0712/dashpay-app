import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_typography.dart';

enum GlassButtonVariant { filled, outlined, ghost, danger, neonOutline }

/// Botón base con estética glass y estados de carga.
class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = GlassButtonVariant.filled,
    this.isLoading = false,
    this.expand = true,
    this.height = 52,
    this.fontSize = 15,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final GlassButtonVariant variant;
  final bool isLoading;
  final bool expand;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final colors = _colorsFor(variant);

    final content = SizedBox(
      height: height,
      width: expand ? double.infinity : null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedOpacity(
            opacity: enabled ? 1 : 0.5,
            duration: const Duration(milliseconds: 180),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: enabled
                    ? colors.background
                    : colors.background.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
                boxShadow: enabled && variant == GlassButtonVariant.filled
                    ? [
                        BoxShadow(
                          color: AppColors.neonWith(0.22),
                          blurRadius: 22,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isLoading)
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.foreground,
                      ),
                    )
                  else if (icon != null) ...[
                    IconTheme.merge(
                      data: IconThemeData(color: colors.foreground),
                      child: icon!,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTypography.base.copyWith(
                        color: colors.foreground,
                        fontWeight: FontWeight.w700,
                        fontSize: fontSize,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: content) : content;
  }

  ({Color background, Color foreground, Color border}) _colorsFor(
    GlassButtonVariant variant,
  ) {
    switch (variant) {
      case GlassButtonVariant.filled:
        return (
          background: AppColors.neon,
          foreground: AppColors.background,
          border: AppColors.neon
        );
      case GlassButtonVariant.danger:
        return (
          background: AppColors.danger,
          foreground: Colors.white,
          border: AppColors.danger
        );
      case GlassButtonVariant.outlined:
        return (
          background: AppColors.glassTint,
          foreground: AppColors.textPrimary,
          border: AppColors.glassBorder
        );
      case GlassButtonVariant.ghost:
        return (
          background: Colors.transparent,
          foreground: AppColors.textSecondary,
          border: Colors.transparent
        );
      case GlassButtonVariant.neonOutline:
        return (
          background: AppColors.neonSoft,
          foreground: AppColors.neon,
          border: AppColors.neonWith(0.5)
        );
    }
  }
}
