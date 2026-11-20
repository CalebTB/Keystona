import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/core/motion/emergency_motion_scope.dart';
import 'package:keystona/core/motion/haptics.dart';
import 'package:keystona/core/motion/sheets/sheet_depth.dart';
import 'package:keystona/core/providers/provider_retry.dart';
import 'package:keystona/core/router/app_router.dart';
import 'package:keystona/core/widgets/aurora/aurora_sheet.dart';
import 'package:keystona/core/widgets/confirm_dialog.dart';

import '../../features/emergency/emergency_test_data.dart';
import '../../support/motion_harness.dart';

/// R6: Emergency screens never animate. Hard cut (0 ms), no haptics, no
/// running tickers. Built on the real Emergency route table
/// (`buildEmergencyRoute`), the same one the app's router uses.
void main() {
  final repo = populatedRepo();

  // Every /emergency/** route. `extra` is what the app passes for that route.
  final routes = <(String, Object?)>[
    (AppRoutes.emergency, null),
    ('/emergency/shutoffs/water', null),
    ('/emergency/shutoffs/water/edit', null),
    ('/emergency/shutoffs/water/local/add', null),
    (AppRoutes.emergencyContacts, null),
    (AppRoutes.emergencyContactsAdd, null),
    ('/emergency/contacts/c1', null),
    ('/emergency/contacts/c1/edit', null),
    (AppRoutes.emergencyInsurance, null),
    (AppRoutes.emergencyInsuranceAdd, null),
    ('/emergency/insurance/edit/policy-1', policy()),
  ];

  Future<GoRouter> pumpRouter(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/start',
      routes: [
        GoRoute(
          path: '/start',
          builder: (_, _) => const Scaffold(body: Text('start')),
        ),
        buildEmergencyRoute(),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        retry: noAutomaticRetry,
        overrides: emergencyOverrides(repo),
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    return router;
  }

  // The route of the page that was just pushed.
  ModalRoute<dynamic> topRoute(WidgetTester tester) =>
      ModalRoute.of(tester.element(find.byType(EmergencyMotionScope).last))!;

  for (final (location, extra) in routes) {
    testWidgets('R6: $location is a hard cut with no haptics and no tickers', (
      tester,
    ) async {
      final recorder = recordHaptics();
      final platform = logPlatformHaptics();
      final router = await pumpRouter(tester);

      // Push: fully visible after ONE pump, with no transition in flight.
      unawaited(router.push<void>(location, extra: extra));
      await tester.pump();
      expect(find.byType(EmergencyMotionScope), findsOneWidget);
      final route = topRoute(tester);
      expect(route.transitionDuration, Duration.zero);
      expect(route.reverseTransitionDuration, Duration.zero);
      expect(route.animation!.value, 1.0);
      expect(route.animation!.status, AnimationStatus.completed);
      expect(route.secondaryAnimation!.value, 0.0);
      expect(tester.takeException(), isNull);

      // Let the screen's data arrive, then nothing may still be ticking.
      await tester.pump();
      await tester.pump();
      expect(
        tester.binding.transientCallbackCount,
        0,
        reason: '$location has a ticker running after it settled',
      );

      // A haptic asked for from this screen, or from a sheet it opened, is
      // swallowed.
      final context = tester.element(find.byType(EmergencyMotionScope));
      AuroraHaptics.success(context);
      AuroraHaptics.selection(tester.element(find.byType(MaterialApp)));
      expect(recorder.isEmpty, isTrue);
      expect(platform.silent, isTrue);

      // Pop: gone after ONE pump.
      router.pop();
      await tester.pump();
      expect(find.byType(EmergencyMotionScope), findsNothing);
      expect(find.text('start'), findsOneWidget);
      expect(tester.binding.transientCallbackCount, 0);
    });
  }

  testWidgets('haptics work again once the Emergency screen is closed', (
    tester,
  ) async {
    final recorder = recordHaptics();
    final router = await pumpRouter(tester);
    unawaited(router.push<void>(AppRoutes.emergency));
    await tester.pump();
    router.pop();
    await tester.pump();
    AuroraHaptics.light(tester.element(find.byType(MaterialApp)));
    expect(recorder.played, [HapticMoment.light]);
  });

  // R6 for sheets and dialogs: opened from an Emergency screen they cut in
  // and out in zero time, never sink the page, and leave no ticker.
  for (final kind in ['AuroraSheet', 'ConfirmDialog']) {
    testWidgets('R6: a $kind opened from Emergency is a hard cut', (
      tester,
    ) async {
      SheetDepth.reset();
      final router = await pumpRouter(tester);
      unawaited(router.push<void>(AppRoutes.emergency));
      await tester.pump();
      await tester.pump();
      final screen = tester.element(find.byType(EmergencyMotionScope));

      const body = Key('emergency-overlay-body');
      if (kind == 'AuroraSheet') {
        unawaited(
          AuroraSheet.showAuto<void>(
            screen,
            child: const SizedBox(key: body, height: 80),
          ),
        );
      } else {
        unawaited(
          ConfirmDialog.show(
            screen,
            title: 'Delete',
            message: 'Sure?',
            confirmLabel: 'Delete',
            onConfirm: () {},
          ),
        );
      }
      // Fully shown after ONE pump, nothing running, the page never sinks.
      await tester.pump();
      final shown = kind == 'AuroraSheet'
          ? find.byKey(body)
          : find.byType(Dialog);
      expect(shown, findsOneWidget);
      final route = ModalRoute.of(tester.element(shown))!;
      expect(route.transitionDuration, Duration.zero);
      expect(route.reverseTransitionDuration, Duration.zero);
      expect(route.animation!.value, 1.0);
      expect(route.animation!.status, AnimationStatus.completed);
      expect(tester.binding.transientCallbackCount, 0);
      expect(SheetDepth.progress.value, 0);

      // Closed after ONE pump.
      Navigator.of(tester.element(shown)).pop();
      await tester.pump();
      expect(shown, findsNothing);
      expect(tester.binding.transientCallbackCount, 0);
      expect(SheetDepth.progress.value, 0);
    });
  }
}
