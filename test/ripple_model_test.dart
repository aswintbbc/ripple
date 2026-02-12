import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:global_ripple/src/ripple_model.dart';
// Note: ripple_model is not exported by global_ripple.dart by default (internal detail),
// but we can import it from src for testing or if we decide to export it.
// Actually, in my implementation plan I said "keeping it internal".
// But testing internal classes is fine in `test/`.

void main() {
  group('RippleModel', () {
    test('getProgress returns 0.0 before start time', () {
      final now = DateTime.now().millisecondsSinceEpoch;
      final ripple = RippleModel(
        id: '1',
        position: const Offset(0, 0),
        color: Colors.blue,
        maxRadius: 100,
        duration: const Duration(milliseconds: 1000),
        startTimeMs: now + 1000, // Future start
      );

      expect(ripple.getProgress(now), 0.0);
    });

    test('getProgress returns correct progress', () {
      final now = DateTime.now().millisecondsSinceEpoch;
      final ripple = RippleModel(
        id: '1',
        position: const Offset(0, 0),
        color: Colors.blue,
        maxRadius: 100,
        duration: const Duration(milliseconds: 1000),
        startTimeMs: now,
      );

      expect(ripple.getProgress(now), 0.0);
      expect(ripple.getProgress(now + 500), 0.5);
      expect(ripple.getProgress(now + 1000), 1.0);
      expect(ripple.getProgress(now + 1500), greaterThan(1.0));
    });
  });
}
