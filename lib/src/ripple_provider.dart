import 'package:flutter/material.dart';
import 'ripple_controller.dart';
import 'ripple_painter.dart';

/// Wraps the application to provide global ripple effects.
class GlobalRippleProvider extends StatefulWidget {
  final Widget child;
  final GlobalRippleController controller;

  const GlobalRippleProvider({
    Key? key,
    required this.child,
    required this.controller,
  }) : super(key: key);

  @override
  State<GlobalRippleProvider> createState() => _GlobalRippleProviderState();
}

class _GlobalRippleProviderState extends State<GlobalRippleProvider>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    widget.controller.setTicker(this);
  }

  @override
  void dispose() {
    widget.controller.disposeTicker();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      textDirection: TextDirection.ltr,
      children: [
        // The main app content
        widget.child,

        // The ripple layer
        // We use IgnorePointer so it doesn't block interactions.
        IgnorePointer(
          ignoring: true,
          child: AnimatedBuilder(
            animation: widget.controller,
            builder: (context, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: RipplePainter(
                  ripples: widget.controller.ripples,
                  currentTimeMs: DateTime.now().millisecondsSinceEpoch,
                ),
              );
            },
          ),
        ),

        // The tap detector layer
        // This must be at the top to catch taps, but it must PASS THEM THROUGH.
        // Listener does exactly that - it report pointers but doesn't claim them exclusively
        // like GestureDetector does for some gestures.
        // However, placing a Listener at the root of a stack over the child
        // might capture events if `behavior` is opaque.
        // We want `translucent` to let hits pass through to the child (buttons etc).
        Positioned.fill(
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (event) {
              // Convert global position to local if needed, but for full screen overlay,
              // local == global assuming the stack fills the screen.
              widget.controller.addRipple(event.position);
            },
            child: const SizedBox.expand(),
          ),
        ),
      ],
    );
  }
}
