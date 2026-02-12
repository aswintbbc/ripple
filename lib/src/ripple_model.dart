import 'dart:ui';

/// Styles of ripple effect.
enum RippleStyle {
  /// A filled circle that fades out. Standard material ink ripple.
  fill,

  /// A ring that expands and fades out.
  stroke,
}

/// Represents a single ripple effect's state.
class RippleModel {
  final String id;
  final Offset position;
  final Color color;
  final double maxRadius;
  final Duration duration;
  final int startTimeMs;
  final RippleStyle style;

  RippleModel({
    required this.id,
    required this.position,
    required this.color,
    required this.maxRadius,
    required this.duration,
    required this.startTimeMs,
    this.style = RippleStyle.fill,
  });

  /// Calculates the current progress of the ripple (0.0 to 1.0).
  /// Returns > 1.0 if the animation is finished.
  double getProgress(int currentTimeMs) {
    if (currentTimeMs < startTimeMs) return 0.0;
    final elapsed = currentTimeMs - startTimeMs;
    return elapsed / duration.inMilliseconds; // ignore: division_optimization
  }
}
