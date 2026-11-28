import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/core/theme/aurora_scale.dart';
import 'package:keystona/core/theme/aurora_sizes.dart';
import 'package:keystona/core/widgets/aurora/aurora_empty_arch.dart';
import 'package:keystona/core/widgets/empty_state.dart';

import '../../support/responsive_harness.dart';

void _noop() {}

/// A page with a tab bar stand-in under the body, like the app shell.
Widget _page() => Scaffold(
  body: const EmptyState(
    icon: Icons.handyman_outlined,
    title: 'Stay ahead of home repairs',
    subtitle:
        "We'll build a personalized maintenance plan based on your home's "
        'systems and climate. Add your first system to get started.',
    actionLabel: 'Add your first task',
    onAction: _noop,
    secondaryLabel: 'Add a system',
    onSecondary: _noop,
  ),
  bottomNavigationBar: SizedBox(
    key: const Key('tabBar'),
    height: AuroraSizes.tabBarHeight,
  ),
);

void main() {
  group('EmptyState arch (A10) is drawn at the board size', () {
    for (final viewport in activeViewports) {
      for (final scale in scalesFor(viewport)) {
        testWidgets('${viewport.name}, text x$scale', (tester) async {
          await pumpScreen(tester, _page, viewport: viewport, textScale: scale);
          expect(tester.takeException(), isNull);

          // The board draws the arch in a 150 pt box (scaled on compact).
          final arch = find.byType(AuroraEmptyArch);
          final factor = tester.element(arch).aurora.of(1);
          final edge = AuroraMotionControls.emptyArchSize * factor;
          expect(tester.getSize(arch), Size.square(edge));
          expect(
            tester.getCenter(arch).dx,
            closeTo(viewport.size.width / 2, 0.5),
          );

          // Title sits under the arch; the page scrolls to the last action,
          // which ends above the tab bar.
          expect(
            tester.getTopLeft(find.text('Stay ahead of home repairs')).dy,
            greaterThanOrEqualTo(tester.getBottomLeft(arch).dy),
          );
          final scroll = find.byType(SingleChildScrollView);
          await tester.drag(scroll, Offset(0, -viewport.size.height * 2));
          await tester.pump();
          final tabTop = tester.getTopLeft(find.byKey(const Key('tabBar'))).dy;
          final secondary = find.text('Add a system');
          expect(tester.getBottomLeft(secondary).dy, lessThanOrEqualTo(tabTop));
          expect(
            tester.getCenter(find.text('Add your first task')).dx,
            closeTo(viewport.size.width / 2, 0.5),
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
