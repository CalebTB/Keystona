import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:keystona/core/motion/motion_scope.dart';
import 'package:keystona/core/widgets/aurora/aurora_pressable.dart';
import 'package:keystona/features/dev/screens/motion_gallery_screen.dart';

import 'motion_scenario.dart';

/// Smoke scenario: drives the debug motion gallery (P0). Each later patch
/// adds its own scenarios beside this one with `runMotionScenario`.
///
///   make motion-perf DEVICE=ID                  (profile mode)
///   make motion-perf DEVICE=ID GATE=60hz        (enforce the 60 Hz gate)
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('motion gallery: scroll, press, switch, expand', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          builder: (context, child) => MotionScope(child: child!),
          home: const MotionGalleryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await runMotionScenario(binding, 'gallery_smoke', () async {
      // Press every third tappable on the page: demos, token replays.
      final pressables = find.byType(AuroraPressable);
      final count = pressables.evaluate().length;
      for (var i = 0; i < count; i += 3) {
        await tester.ensureVisible(pressables.at(i));
        await tester.pump();
        await tester.tap(pressables.at(i), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 400));
      }

      final scroll = find.byType(Scrollable).first;
      await tester.fling(scroll, const Offset(0, -600), 2000);
      await tester.pumpAndSettle();
      await tester.fling(scroll, const Offset(0, 600), 2000);
      await tester.pumpAndSettle();
    });
  });
}
