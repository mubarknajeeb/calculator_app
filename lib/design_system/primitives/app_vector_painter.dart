import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Draws an animated rotating SweepGradient border isolated inside RepaintBoundary.
class AuroraBorderPainter extends CustomPainter {
  final double progress;
  final double radius;
  final double strokeWidth;
  final List<Color> colors;

  AuroraBorderPainter({
    required this.progress,
    required this.radius,
    this.strokeWidth = 1.8,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(radius),
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = SweepGradient(
        colors: colors,
        transform: GradientRotation(progress * math.pi * 2),
      ).createShader(rect);

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant AuroraBorderPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

class AppVectorPainter extends StatelessWidget {
  final CustomPainter painter;
  final Widget? child;

  const AppVectorPainter({
    super.key,
    required this.painter,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: painter,
        child: child,
      ),
    );
  }
}
