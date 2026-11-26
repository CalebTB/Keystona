import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_reveal.dart';
import 'package:keystona/core/widgets/loading_skeleton_card.dart';
import 'package:keystona/features/home_profile/screens/appliances_screen.dart';

import 'c_support.dart';

double _opacity(WidgetTester t, int index) => t
    .widget<Opacity>(
      find
          .descendant(
            of: find.byWidgetPredicate(
              (w) => w is AuroraRevealItem && w.index == index,
            ),
            matching: find.byType(Opacity),
          )
          .first,
    )
    .opacity;

void main() {
  testWidgets('C10: skeleton, then the reveal, then everything at rest', (
    tester,
  ) async {
    final gate = Completer<void>();
    final repo = FakeAppliancesRepository(kitAppliances(), gate: gate);
    await openScreen(
      tester,
      AppliancesScreen(today: kToday),
      overrides: cOverrides(appliances: repo),
    );
    expect(find.byType(LoadingSkeletonCard), findsNWidgets(3));
    gate.complete();
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_opacity(tester, 2), lessThan(1), reason: 'rows are revealing');
    await settle(tester);
    expect(find.byType(LoadingSkeletonCard), findsNothing);
    for (final i in [0, 1, 2, 3, 4]) {
      expect(_opacity(tester, i), 1);
    }
  });
}
