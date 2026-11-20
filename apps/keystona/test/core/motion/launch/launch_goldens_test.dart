import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/launch/launch_frame.dart';
import 'package:keystona/core/motion/launch/launch_gate.dart';
import 'package:keystona/core/theme/aurora_colors.dart';

import '../../../support/motion_harness.dart';

/// A1 and A2 at 0 / 210 / 400 / 740 ms. Painter and transform only (the
/// wordmark starts after 1.1 s). Regenerate:
///   flutter test test/core/motion/launch --update-goldens
const _frame = Key('frame');

Future<void> _run(WidgetTester t, LaunchKind kind, String name) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    motionApp(
      RepaintBoundary(
        key: _frame,
        child: SizedBox.expand(
          child: ColoredBox(
            color: AuroraColors.paper,
            child: LaunchPlayer(kind: kind, wordmark: 'Keystona', onDone: () {}),
          ),
        ),
      ),
    ),
  );
  await pumpAtMs(
    t,
    [0, 210, 400, 740],
    onFrame: (ms) => expectLater(
      find.byKey(_frame),
      matchesGoldenFile('../../../goldens/motion/${name}_${ms}ms.png'),
    ),
  );
  await t.pumpAndSettle(const Duration(seconds: 3));
}

void main() {
  testWidgets('A1 first launch', (t) => _run(t, LaunchKind.firstLaunch, 'launch_a1'));
  testWidgets('A2 every open', (t) => _run(t, LaunchKind.everyDay, 'launch_a2'));
}
