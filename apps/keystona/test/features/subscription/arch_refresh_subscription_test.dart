import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/arch/arch_painter.dart';
import 'package:keystona/core/widgets/aurora/aurora_arch_refresh.dart';
import 'package:keystona/features/subscription/screens/plan_screen.dart';
import 'package:keystona/features/subscription/screens/premium_screen.dart';

import '../../support/settings_fixtures.dart';
import 'subscription_test_support.dart';

void main() {
  testWidgets('Premium pulls with the arch', (t) async {
    await pumpScoped(
      t,
      const PremiumScreen(),
      overrides: subscriptionOverrides(),
    );
    expect(find.byType(AuroraArchRefresh, skipOffstage: false), findsOneWidget);
  });

  testWidgets(
    'Plan pulls with the arch and a pull refreshes',
    (t) async {
      await pumpScoped(
        t,
        PlanScreen(clock: () => SettingsFixtures.today),
        overrides: subscriptionOverrides(),
      );
      expect(
        find.byType(AuroraArchRefresh, skipOffstage: false),
        findsOneWidget,
      );
      final before = t.widget<AuroraArchRefresh>(
        find.byType(AuroraArchRefresh, skipOffstage: false),
      );
      expect(before.onRefresh, isNotNull);
      await t.fling(find.byType(CustomScrollView), const Offset(0, 300), 1000);
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      // The pull overscrolled and the arch is drawing.
      expect(find.byType(ArchMark), findsOneWidget);
      await t.pumpAndSettle();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
