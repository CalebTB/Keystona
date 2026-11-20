import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/routes/aurora_page.dart';
import 'package:keystona/core/motion/routes/tab_stack.dart';

import '../../../support/motion_harness.dart';

/// Text-free goldens: plain coloured boxes as pages, mid-transition.
const _size = Size(200, 400);

void main() {
  Future<void> setup(WidgetTester tester) async {
    tester.view.physicalSize = _size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  for (final dialog in [false, true]) {
    testWidgets('B1 ${dialog ? 'fullscreen dialog' : 'push'} mid-transition', (
      tester,
    ) async {
      await setup(tester);
      await tester.pumpWidget(
        const MaterialApp(
          home: ColoredBox(color: Color(0xFFEFE9DD), child: SizedBox.expand()),
        ),
      );
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.push(
        AuroraPage<void>(
          fullscreenDialog: dialog,
          child: const ColoredBox(
            color: Color(0xFFE8503A),
            child: SizedBox.expand(),
          ),
        ).createRoute(nav.context),
      );
      await tester.pump();
      await pumpAtMs(tester, [150]);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          '../../../goldens/motion/route_${dialog ? 'dialog' : 'push'}_150ms.png',
        ),
      );
      await tester.pumpAndSettle();
    });
  }

  testWidgets('B6 tab switch mid-transition', (tester) async {
    await setup(tester);
    Widget stack(int i) => MaterialApp(
      home: AuroraTabStack(
        currentIndex: i,
        children: const [
          ColoredBox(color: Color(0xFFEFE9DD), child: SizedBox.expand()),
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 120,
              height: 120,
              child: ColoredBox(color: Color(0xFF2F5BEA)),
            ),
          ),
        ],
      ),
    );
    await tester.pumpWidget(stack(0));
    await tester.pumpWidget(stack(1));
    await pumpAtMs(tester, [60]);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../../goldens/motion/tab_switch_60ms.png'),
    );
    await tester.pumpAndSettle();
  });
}
