import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Loader reutilizable de DashPay.
/// Referencia: assets/designs/Loader con animacion giratoria Inicio.png
class AppLoader extends StatefulWidget {
  const AppLoader({super.key, this.size = 128});

  final double size;

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          size: Size.square(widget.size),
          painter: _LoaderArcPainter(progress: _controller.value),
        );
      },
    );
  }
}

class _LoaderArcPainter extends CustomPainter {
  _LoaderArcPainter({required this.progress});

  final double progress;

  static const Color _darkBlue = Color(0xFF0B3D91);
  static const Color _green = Color(0xFF1AFA5D);
  static const Color _white = Color(0xFFFFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final strokeWidth = size.width * 0.115;
    final radius = (size.width - strokeWidth) / 2 - 6;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final rotation = progress * math.pi * 2;
    final pulse = (math.sin(progress * math.pi * 2) + 1) / 2;
    final easedPulse = Curves.easeInOutSine.transform(pulse);
    final sweep = math.pi * (1.20 + 0.45 * easedPulse);
    final start = -math.pi / 2 + rotation;

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = Colors.white.withValues(alpha: 0.04);
    canvas.drawCircle(center, radius, trackPaint);

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 8
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
      ..shader = SweepGradient(
        startAngle: start,
        endAngle: start + sweep,
        colors: const [
          Color(0x000B3D91),
          Color(0x440B3D91),
          Color(0x441AFA5D),
          Color(0x44FFFFFF),
          Color(0x00FFFFFF),
        ],
        stops: const [0.0, 0.25, 0.52, 0.88, 1.0],
      ).createShader(rect);
    canvas.drawArc(rect, start, sweep, false, glowPaint);

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: start,
        endAngle: start + sweep,
        colors: const [
          Color(0x000B3D91),
          _darkBlue,
          _darkBlue,
          _green,
          _green,
          _white,
          _white,
          Color(0xE6FFFFFF),
        ],
        stops: const [0.0, 0.04, 0.30, 0.42, 0.62, 0.74, 0.94, 1.0],
      ).createShader(rect);
    canvas.drawArc(rect, start, sweep, false, arcPaint);

    final endAngle = start + sweep;
    final endPoint = Offset(
      center.dx + math.cos(endAngle) * radius,
      center.dy + math.sin(endAngle) * radius,
    );

    final capGlow = Paint()
      ..color = _white.withValues(alpha: 0.30)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.drawCircle(endPoint, strokeWidth * 0.58, capGlow);

    final cap = Paint()..color = _white;
    canvas.drawCircle(endPoint, strokeWidth * 0.36, cap);
  }

  @override
  bool shouldRepaint(covariant _LoaderArcPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
