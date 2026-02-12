import 'dart:math';
import 'package:flutter/material.dart';
import 'ripple_model.dart';

/// Paints the ripples on a canvas.
class RipplePainter extends CustomPainter {
  final List<RippleModel> ripples;
  final int currentTimeMs;

  RipplePainter({required this.ripples, required this.currentTimeMs});

  @override
  void paint(Canvas canvas, Size size) {
    for (final ripple in ripples) {
      final progress = ripple.getProgress(currentTimeMs);
      if (progress >= 1.0) continue;

      // Ease out cubic for smoother expansion
      final easeProgress = 1 - pow(1 - progress, 3);
      final currentRadius = ripple.maxRadius * easeProgress;

      // Fade out opacity as it expands
      // ignore: deprecated_member_use
      final opacity = (1.0 - progress) * ripple.color.opacity;
      // ignore: deprecated_member_use
      final paintColor = ripple.color.withOpacity(opacity.clamp(0.0, 1.0));

      final paint = Paint()..color = paintColor;

      if (ripple.style == RippleStyle.stroke) {
        paint.style = PaintingStyle.stroke;

        // Draw main wave
        paint.strokeWidth = 4.0 * (1.0 - easeProgress);
        canvas.drawCircle(ripple.position, currentRadius.toDouble(), paint);

        // Draw second wave (echo)
        final radius2 = currentRadius * 0.75;
        if (radius2 > 0) {
          final opacity2 = opacity * 0.7; // Faint echo
          // ignore: deprecated_member_use
          paint.color = ripple.color.withOpacity(opacity2.clamp(0.0, 1.0));
          paint.strokeWidth = 3.0 * (1.0 - easeProgress);
          canvas.drawCircle(ripple.position, radius2.toDouble(), paint);
        }

        // Draw third wave (echo)
        final radius3 = currentRadius * 0.5;
        if (radius3 > 0) {
          final opacity3 = opacity * 0.4; // Fainter echo
          // ignore: deprecated_member_use
          paint.color = ripple.color.withOpacity(opacity3.clamp(0.0, 1.0));
          paint.strokeWidth = 2.0 * (1.0 - easeProgress);
          canvas.drawCircle(ripple.position, radius3.toDouble(), paint);
        }
      } else {
        paint.style = PaintingStyle.fill;
        canvas.drawCircle(ripple.position, currentRadius.toDouble(), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant RipplePainter oldDelegate) {
    // Always repaint if there are active ripples, as animation is continuous.
    // Optimization: check if lists are empty/same, but new instances are passed on each tick.
    return true;
  }
}
