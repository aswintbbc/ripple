import 'dart:collection';
import 'package:flutter/scheduler.dart';
import 'ripple_model.dart';
import 'package:flutter/material.dart';

/// Manages the state and animation loop for global ripples.
class GlobalRippleController extends ChangeNotifier {
  final List<RippleModel> _ripples = [];
  Ticker? _ticker;
  bool _isDisposed = false;

  UnmodifiableListView<RippleModel> get ripples =>
      UnmodifiableListView(_ripples);

  /// Default configuration
  Color defaultIsRippleColor =
      Colors.blue.withOpacity(0.2); // ignore: deprecated_member_use
  double defaultRadius = 100.0;
  Duration defaultDuration = const Duration(milliseconds: 600);
  RippleStyle defaultStyle = RippleStyle.fill;

  /// Adds a new ripple at the specified [position].
  void addRipple(
    Offset position, {
    Color? color,
    double? radius,
    Duration? duration,
    RippleStyle? style,
  }) {
    if (_isDisposed) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    _ripples.add(
      RippleModel(
        id: now.toString() + _ripples.length.toString(), // Simple unique ID
        position: position,
        color: color ?? defaultIsRippleColor, // ignore: deprecated_member_use
        maxRadius: radius ?? defaultRadius,
        duration: duration ?? defaultDuration,
        startTimeMs: now,
        style: style ?? defaultStyle,
      ),
    );

    _startTicker();
  }

  void _startTicker() {
    if (_ticker?.isActive ?? false) return;
    if (_isDisposed) return;

    // We notify listeners to ensure the painter draws the new ripple immediately.
    notifyListeners();

    _ticker?.start();
  }

  void setTicker(TickerProvider provider) {
    _ticker = provider.createTicker(_onTick);
  }

  /// Disposes the current ticker if active.
  /// Should be called when the TickerProvider (e.g. GlobalRippleProvider) is disposed.
  void disposeTicker() {
    _ticker?.dispose();
    _ticker = null;
  }

  void _onTick(Duration elapsed) {
    if (_ripples.isEmpty) {
      _ticker?.stop();
      return;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    // Remove finished ripples
    _ripples.removeWhere((ripple) => ripple.getProgress(now) >= 1.0);

    if (_ripples.isEmpty) {
      _ticker?.stop();
    }

    // Notify to trigger repaint
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _ticker?.dispose();
    super.dispose();
  }
}
