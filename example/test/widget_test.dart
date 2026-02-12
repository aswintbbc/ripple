import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: avoid_relative_lib_imports
import '../lib/main.dart';
import 'package:global_ripple/global_ripple.dart';

void main() {
  testWidgets('Global ripple style test', (WidgetTester tester) async {
    await tester.pumpWidget(const DemoApp());

    // Find the GlobalRippleProvider
    final providerFinder = find.byType(GlobalRippleProvider);
    final GlobalRippleProvider provider = tester.widget(providerFinder);

    // Initial state: Default style should be fill (Material)
    expect(provider.controller.defaultStyle, equals(RippleStyle.fill));

    // Tap to add a ripple
    await tester.tapAt(const Offset(400, 300));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    // Verify ripple added with fill style
    expect(provider.controller.ripples.length, equals(1));
    expect(provider.controller.ripples.first.style, equals(RippleStyle.fill));

    // Wait for the ripple correctly before toggling
    await tester.runAsync(() async {
      await Future.delayed(const Duration(milliseconds: 1200));
    });
    await tester.pump();

    // Toggle to Water style
    await tester.tap(find.byType(Switch));
    // Use manual pump instead of pumpAndSettle to avoid timeouts with DateTime.now animations
    await tester.pump();
    await tester
        .pump(const Duration(milliseconds: 500)); // Wait for switch animation

    // Tap to add another ripple
    await tester.tapAt(const Offset(400, 300));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    // Verify new ripple has stroke style
    // Note: older ripple might still be there or gone depending on duration.
    // Let's check the last added ripple.
    expect(provider.controller.ripples.last.style, equals(RippleStyle.stroke));
  });

  testWidgets('Global ripple smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DemoApp());

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Initial check: No ripples should be active.
    final providerFinder = find.byType(GlobalRippleProvider);
    expect(providerFinder, findsOneWidget);

    final GlobalRippleProvider provider = tester.widget(providerFinder);
    expect(provider.controller.ripples.isEmpty, isTrue);

    // Tap somewhere on the screen (center).
    await tester.tapAt(const Offset(400, 300));
    // We don't pump yet, or maybe pump a frame to register the event?
    // Listener onPointerDown handles immediately, but we might need a microtask.

    // Pump a frame to allow the controller to update and ticker to start
    await tester.pump();
    await tester
        .pump(const Duration(milliseconds: 10)); // Advance time slightly

    // Verify a ripple was added.
    expect(provider.controller.ripples.length, equals(1));

    // Verify the counter didn't change (because we didn't tap the FAB or button)
    expect(find.text('0'), findsOneWidget);

    // Now tap the button to verify pass-through
    await tester.tap(find.text('Tap Me (Pass-through check)'));
    await tester.pump();

    // Verify counter incremented
    expect(find.text('1'), findsOneWidget);

    // Verify we have another ripple from that tap too
    expect(provider.controller.ripples.length, greaterThanOrEqualTo(1));

    // Wait for ripples to disappear (default duration is 1000ms in example)
    // We use runAsync to allow real wall-clock time to pass.
    await tester.runAsync(() async {
      await Future.delayed(const Duration(milliseconds: 1200));
    });
    await tester.pump();

    // Verify ripples are gone
    expect(provider.controller.ripples.isEmpty, isTrue);
  });
}
