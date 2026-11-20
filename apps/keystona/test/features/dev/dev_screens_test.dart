import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/dev/dev_switches.dart';
import 'package:keystona/core/motion/motion_debug.dart';
import 'package:keystona/core/motion/motion_scope.dart';
import 'package:keystona/features/dev/screens/dev_screen.dart';
import 'package:keystona/core/widgets/aurora/aurora_toggle_row.dart';
import 'package:keystona/features/dev/screens/motion_gallery_screen.dart';

import '../../support/responsive_harness.dart';

Widget _scoped(Widget app) => ProviderScope(
  child: Builder(builder: (_) => app),
);

Finder _switch(String label) => find.byWidgetPredicate(
  (w) => w is AuroraSwitch && w.semanticLabel == label,
);

void main() {
  testResponsive('Developer screen', () => const DevScreen(), wrap: _scoped);
  testResponsive(
    'Motion gallery',
    () => const MotionGalleryScreen(),
    wrap: _scoped,
  );

  testWidgets('Developer switches drive the providers', (tester) async {
    await tester.pumpWidget(
      _scoped(const MaterialApp(home: Scaffold(body: DevScreen()))),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DevScreen)),
    );
    expect(container.read(devSwitchesProvider).forceOffline, isFalse);

    await tester.ensureVisible(_switch('Force offline'));
    await tester.tap(_switch('Force offline'));
    await tester.pump();
    expect(container.read(devSwitchesProvider).forceOffline, isTrue);

    await tester.ensureVisible(_switch('Fail next save'));
    await tester.tap(_switch('Fail next save'));
    await tester.pump();
    expect(container.read(devSwitchesProvider).failNextSave, isTrue);
    expect(container.read(devSwitchesProvider).failNextUpload, isFalse);
  });

  testWidgets('Motion gallery switches reach the motion scope', (tester) async {
    await tester.pumpWidget(
      _scoped(
        MaterialApp(
          builder: (context, child) => MotionScope(child: child!),
          home: const Scaffold(body: MotionGalleryScreen()),
        ),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MotionGalleryScreen)),
    );
    await tester.tap(_switch('Reduce Motion'));
    await tester.pump();
    expect(container.read(motionDebugProvider).reduceMotion, isTrue);

    await tester.ensureVisible(_switch('Flag: blur'));
    await tester.tap(_switch('Flag: blur'));
    await tester.pump();
    expect(container.read(motionDebugProvider).disabledGroups, hasLength(1));
  });
}
