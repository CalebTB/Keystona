import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_skeleton_scope.dart';
import 'package:keystona/core/widgets/loading_skeleton_card.dart';

import '../../../support/motion_harness.dart';

Widget _cards(int n) => AuroraSkeletonScope(
  child: Scaffold(
    body: Column(
      children: [
        for (var i = 0; i < n; i++) const LoadingSkeletonCard(height: 40),
      ],
    ),
  ),
);

void main() {
  testWidgets('renders without a scope, static, no ticker', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoadingSkeletonCard(height: 40)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('no ticker when no card is on screen', (tester) async {
    await tester.pumpWidget(
      motionApp(const AuroraSkeletonScope(child: SizedBox())),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('two cards share one ticker; it stops when they leave', (
    tester,
  ) async {
    await tester.pumpWidget(motionApp(_cards(2)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.transientCallbackCount, 1);

    await tester.pumpWidget(
      motionApp(const AuroraSkeletonScope(child: SizedBox())),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('shared phase advances for every card', (tester) async {
    late AuroraShimmer shimmer;
    await tester.pumpWidget(
      motionApp(
        AuroraSkeletonScope(
          child: Builder(
            builder: (context) {
              shimmer = AuroraSkeletonScope.maybeOf(context)!;
              return const Column(
                children: [
                  LoadingSkeletonCard(height: 20),
                  LoadingSkeletonCard(height: 20),
                ],
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(shimmer.phase.value, closeTo(0.5, 0.05));
  });

  testWidgets('Reduce Motion: static base, no ticker', (tester) async {
    await tester.pumpWidget(motionApp(_cards(2), reduceMotion: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('Low Power Mode: shimmer loop off', (tester) async {
    await tester.pumpWidget(motionApp(_cards(2), lowPower: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('a card in a hidden tab (TickerMode off) does not subscribe', (
    tester,
  ) async {
    await tester.pumpWidget(
      motionApp(
        AuroraSkeletonScope(
          child: TickerMode(
            enabled: false,
            child: const LoadingSkeletonCard(height: 20),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.transientCallbackCount, 0);
  });
}
