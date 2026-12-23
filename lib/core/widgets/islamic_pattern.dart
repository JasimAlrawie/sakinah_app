import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Reusable CustomPainter drawing a subtle 8-pointed Islamic geometric star
/// lattice (Rub el Hizb motif) at low opacity (`0.04–0.07`).
class IslamicPatternPainter extends CustomPainter {
  final Color color;
  final double opacity;
  final double cellSize;
  final double strokeWidth;

  const IslamicPatternPainter({
    required this.color,
    this.opacity = 0.055,
    this.cellSize = 56,
    this.strokeWidth = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(opacity.clamp(0.02, 0.12))
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final cols = (size.width / cellSize).ceil() + 2;
    final rows = (size.height / cellSize).ceil() + 2;
    final radius = cellSize * 0.34;

    for (var row = -1; row < rows; row++) {
      for (var col = -1; col < cols; col++) {
        final offsetX = row.isOdd ? cellSize * 0.5 : 0.0;
        final cx = col * cellSize + offsetX;
        final cy = row * cellSize;
        _drawEightPointedStar(canvas, Offset(cx, cy), radius, paint);
      }
    }
  }

  void _drawEightPointedStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    // Two overlapping squares rotated by 45 degrees form an authentic 8-pointed star.
    final path = Path();
    for (var square = 0; square < 2; square++) {
      final baseAngle = square * (math.pi / 4);
      for (var i = 0; i < 4; i++) {
        final angle = baseAngle + i * (math.pi / 2);
        final x = center.dx + radius * math.cos(angle);
        final y = center.dy + radius * math.sin(angle);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
    }
    canvas.drawPath(path, paint);

    // Subtle inner octagon dot connector
    canvas.drawCircle(center, radius * 0.18, paint);
  }

  @override
  bool shouldRepaint(covariant IslamicPatternPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.opacity != opacity ||
        oldDelegate.cellSize != cellSize ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Convenience widget wrapping content with the subtle Islamic star lattice.
class IslamicPatternBackground extends StatelessWidget {
  final Widget child;
  final double opacity;
  final double cellSize;
  final BorderRadius? borderRadius;

  const IslamicPatternBackground({
    super.key,
    required this.child,
    this.opacity = 0.055,
    this.cellSize = 56,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final patternColor = Theme.of(context).colorScheme.primary;
    final content = Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: IslamicPatternPainter(
                color: patternColor,
                opacity: opacity,
                cellSize: cellSize,
              ),
            ),
          ),
        ),
        child,
      ],
    );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return content;
  }
}
