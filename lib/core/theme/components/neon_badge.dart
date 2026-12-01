import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_typography.dart';

/// Etiqueta tipo pill para estados (BCV, pagado, rol, riesgo, etc.).
class NeonBadge extends StatelessWidget {
  const NeonBadge({
    super.key,
    required this.label,
    this.color = AppColors.neon,
    this.icon,
    this.filled = false,
    this.fontSize = 11,
  });

  final String label;
  final Color color;
  final Widget? icon;
  final bool filled;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: filled ? color.withValues(alpha: 0.16) : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          if (icon != null) ...[
            const SizedBox(width: 5),
            icon!,
          ],
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTypography.xs.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: fontSize,
            ),
          ),
        ],
      ),
    );
  }
}
