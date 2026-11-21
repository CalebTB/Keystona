import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_reveal.dart';

import '../../../support/motion_harness.dart';

Widget _group({bool play = true}) => AuroraRevealGroup(
  play: play,
  child: const Column(
    children: [
      AuroraRevealItem(index: 0, child: SizedBox(key: Key('a'), height: 20)),
      AuroraRevealItem(index: 1, child: SizedBox(key: Key('b'), height: 20)),
      AuroraRevealItem(index: 20, child: SizedBox(key: Key('z'), height: 20)),
    ],
  ),
);

double _opacity(WidgetTester t, String key) => t
    .widget<Opacity>(
      find.ancestor(of: find.byKey(Key(key)), matching: find.byType(Opacity)),
    )
    .opacity;

double _dy(WidgetTester t, String key) {
  final box = t.widget<Transform>(
    find
        .ancestor(of: find.byKey(Key(key)), matching: find.byType(Transform))
        .first,
  );
  return box.transform.getTranslation().y;
}

void main() {
  testWidgets('item outside a group renders its child as is', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AuroraRevealItem(index: 0, child: Text('hi'))),
    );
    expect(find.text('hi'), findsOneWidget);
    expect(find.byType(Opacity), findsNothing);
  });

  testWidgets('blocks fade up 70 ms apart, first 50 ms in', (tester) async {
    await tester.pumpWidget(motionApp(_group()));
    await tester.pump(); // post-frame: controller starts
    // t = 0: nothing visible yet, 10 px low.
    expect(_opacity(tester, 'a'), 0);
    expect(_dy(tester, 'a'), closeTo(10, 0.01));
    // t = 50 ms: block 0 starts; block 1 not until 120 ms.
    await tester.pump(const Duration(milliseconds: 50));
    expect(_opacity(tester, 'a'), closeTo(0, 0.01));
    await tester.pump(const Duration(milliseconds: 100)); // 150 ms
    expect(_opacity(tester, 'a'), greaterThan(0.3));
    expect(_opacity(tester, 'b'), lessThan(_opacity(tester, 'a')));
    expect(_opacity(tester, 'b'), greaterThan(0));
    await tester.pump(const Duration(milliseconds: 700)); // done
    for (final k in ['a', 'b', 'z']) {
      expect(_opacity(tester, k), 1);
      expect(_dy(tester, k), closeTo(0, 0.01));
    }
  });

  testWidgets('index is capped at the 8th block', (tester) async {
    await tester.pumpWidget(motionApp(_group()));
    await tester.pump();
    // The capped block (index 20 -> 7) starts at 50 + 490 = 540 ms.
    await tester.pump(const Duration(milliseconds: 500));
    expect(_opacity(tester, 'z'), 0);
    await tester.pump(const Duration(milliseconds: 40 + 250));
    expect(_opacity(tester, 'z'), 1);
  });

  testWidgets('play false shows everything at rest', (tester) async {
    await tester.pumpWidget(motionApp(_group(play: false)));
    await tester.pump();
    expect(_opacity(tester, 'a'), 1);
    expect(_dy(tester, 'a'), 0);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('Reduce Motion: a 150 ms crossfade, no rise', (tester) async {
    await tester.pumpWidget(motionApp(_group(), reduceMotion: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 75));
    final a = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.byKey(const Key('a')),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    expect(a.opacity.value, closeTo(0.5, 0.05));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester
          .widget<FadeTransition>(
            find
                .ancestor(
                  of: find.byKey(const Key('b')),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity
          .value,
      1,
    );
  });

  group('AuroraSkeletonSwitcher', () {
    Widget host(bool loading) => motionApp(
      AuroraSkeletonSwitcher(
        loading: loading,
        skeleton: const SizedBox(key: Key('skeleton'), height: 50),
        child: const AuroraRevealItem(
          index: 0,
          child: SizedBox(key: Key('a'), height: 20),
        ),
      ),
    );

    testWidgets('loading shows only the skeleton', (tester) async {
      await tester.pumpWidget(host(true));
      expect(find.byKey(const Key('skeleton')), findsOneWidget);
      expect(find.byKey(const Key('a')), findsNothing);
    });

    testWidgets('never loading shows the child at rest', (tester) async {
      await tester.pumpWidget(host(false));
      await tester.pump();
      expect(find.byKey(const Key('skeleton')), findsNothing);
      expect(_opacity(tester, 'a'), 1);
    });

    testWidgets('data arrives: skeleton fades 250 ms while content reveals', (
      tester,
    ) async {
      await tester.pumpWidget(host(true));
      await tester.pumpWidget(host(false));
      await tester.pump(); // reveal starts
      expect(find.byKey(const Key('skeleton')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 125));
      final fade = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.byKey(const Key('skeleton')),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, inExclusiveRange(0, 1));
      expect(_opacity(tester, 'a'), lessThan(1));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byKey(const Key('skeleton')), findsNothing);
      await tester.pump(const Duration(milliseconds: 700));
      expect(_opacity(tester, 'a'), 1);
    });

    testWidgets('a rebuild with data does not replay the reveal', (
      tester,
    ) async {
      await tester.pumpWidget(host(true));
      await tester.pumpWidget(host(false));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pumpWidget(host(false));
      await tester.pump();
      expect(_opacity(tester, 'a'), 1);
    });
  });
}
