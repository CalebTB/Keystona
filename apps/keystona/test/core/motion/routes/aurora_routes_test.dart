import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/haptics.dart';
import 'package:keystona/core/motion/routes/aurora_card_page.dart';
import 'package:keystona/core/motion/routes/aurora_page.dart';
import 'package:keystona/core/motion/routes/aurora_search_page.dart';
import 'package:keystona/core/motion/routes/aurora_step_page.dart';
import 'package:keystona/core/motion/routes/tab_stack.dart';
import 'package:keystona/core/router/app_shell.dart';

import '../../../support/motion_harness.dart';

const _home = Key('home');
const _page = Key('page');
const _size = Size(400, 800);

Widget _box(Key key, Color color) =>
    ColoredBox(key: key, color: color, child: const SizedBox.expand());

Future<NavigatorState> _pumpApp(
  WidgetTester tester, {
  bool reduce = false,
}) async {
  tester.view.physicalSize = _size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
        child: child!,
      ),
      home: _box(_home, Colors.white),
    ),
  );
  return tester.state<NavigatorState>(find.byType(Navigator));
}

Future<void> _push(
  WidgetTester tester,
  NavigatorState nav,
  Page<void> page,
) async {
  nav.push(page.createRoute(nav.context));
  await tester.pump();
}

Offset _pageTopLeft(WidgetTester tester) =>
    tester.getTopLeft(find.byKey(_page));

void main() {
  setUp(AuroraStepPage.debugReset);

  group('B1 AuroraPage', () {
    testWidgets('push is mid-way at 175 ms and settled by 350', (tester) async {
      final nav = await _pumpApp(tester);
      await _push(
        tester,
        nav,
        AuroraPage<void>(child: _box(_page, Colors.red)),
      );
      await tester.pump(const Duration(milliseconds: 175));
      final x = _pageTopLeft(tester).dx;
      expect(x, greaterThan(0));
      expect(x, lessThan(_size.width));
      await tester.pump(const Duration(milliseconds: 176));
      expect(_pageTopLeft(tester).dx, 0);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('pop settles by 300 ms', (tester) async {
      final nav = await _pumpApp(tester);
      await _push(
        tester,
        nav,
        AuroraPage<void>(child: _box(_page, Colors.red)),
      );
      await tester.pumpAndSettle();
      nav.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byKey(_page), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 151));
      expect(find.byKey(_page), findsNothing);
    });

    testWidgets('a fullscreen dialog slides up and settles by 420 ms', (
      tester,
    ) async {
      final nav = await _pumpApp(tester);
      await _push(
        tester,
        nav,
        AuroraPage<void>(
          fullscreenDialog: true,
          child: _box(_page, Colors.red),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      final y = _pageTopLeft(tester).dy;
      expect(y, greaterThan(0));
      expect(y, lessThan(_size.height));
      expect(_pageTopLeft(tester).dx, 0);
      await tester.pump(const Duration(milliseconds: 221));
      expect(_pageTopLeft(tester), Offset.zero);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('Reduce Motion crossfades and settles by 150 ms', (
      tester,
    ) async {
      final nav = await _pumpApp(tester, reduce: true);
      await _push(
        tester,
        nav,
        AuroraPage<void>(child: _box(_page, Colors.red)),
      );
      await tester.pump(const Duration(milliseconds: 75));
      expect(_pageTopLeft(tester).dx, 0, reason: 'no slide');
      final fade = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.byKey(_page),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, inExclusiveRange(0, 1));
      await tester.pump(const Duration(milliseconds: 76));
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('B2 AuroraCardPage', () {
    const origin = Rect.fromLTWH(20, 300, 360, 100);

    Rect pageRect(WidgetTester tester) => tester.getRect(
      find
          .ancestor(of: find.byKey(_page), matching: find.byType(ClipRRect))
          .first,
    );

    testWidgets('starts at the origin rect and grows to full screen', (
      tester,
    ) async {
      final nav = await _pumpApp(tester);
      await _push(
        tester,
        nav,
        AuroraCardPage<void>(origin: origin, child: _box(_page, Colors.red)),
      );
      await tester.pump();
      expect(pageRect(tester).left, closeTo(origin.left, 1));
      expect(pageRect(tester).top, closeTo(origin.top, 1));
      expect(pageRect(tester).width, closeTo(origin.width, 1));
      await tester.pump(const Duration(milliseconds: 200));
      final mid = pageRect(tester);
      expect(mid.width, greaterThan(origin.width));
      expect(mid.width, lessThan(_size.width + 1));
      await tester.pump(const Duration(milliseconds: 251));
      expect(pageRect(tester), Offset.zero & _size);
    });

    testWidgets('shrinks back into the same rect and is gone by 350 ms', (
      tester,
    ) async {
      final nav = await _pumpApp(tester);
      await _push(
        tester,
        nav,
        AuroraCardPage<void>(origin: origin, child: _box(_page, Colors.red)),
      );
      await tester.pumpAndSettle();
      nav.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 175));
      final mid = pageRect(tester);
      expect(mid.width, lessThan(_size.width));
      expect(mid.width, greaterThan(origin.width));
      await tester.pump(const Duration(milliseconds: 176));
      expect(find.byKey(_page), findsNothing);
    });

    testWidgets('without an origin the route falls back to B1', (tester) async {
      final nav = await _pumpApp(tester);
      await _push(
        tester,
        nav,
        AuroraPage<void>(child: _box(_page, Colors.red)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ClipRRect), findsNothing);
      expect(_pageTopLeft(tester), Offset.zero);
    });
  });

  group('B5 AuroraStepPage', () {
    testWidgets('direction reverses when going back a step', (tester) async {
      final nav = await _pumpApp(tester);
      await _push(
        tester,
        nav,
        AuroraStepPage<void>(
          index: 1,
          child: _box(const Key('s1'), Colors.red),
        ),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 1));
      await _push(
        tester,
        nav,
        AuroraStepPage<void>(
          index: 2,
          child: _box(const Key('s2'), Colors.green),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getTopLeft(find.byKey(const Key('s2'))).dx, greaterThan(0));
      await tester.pumpAndSettle();
      await _push(
        tester,
        nav,
        AuroraStepPage<void>(
          index: 0,
          child: _box(const Key('s0'), Colors.blue),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getTopLeft(find.byKey(const Key('s0'))).dx, lessThan(0));
      await tester.pumpAndSettle();
    });

    testWidgets('the switcher slides new content in from the right', (
      tester,
    ) async {
      Widget app(int i) => MaterialApp(
        home: AuroraStepSwitcher(
          stepKey: 'k$i',
          index: i,
          child: _box(Key('c$i'), Colors.red),
        ),
      );
      await tester.pumpWidget(app(0));
      await tester.pumpWidget(app(1));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getTopLeft(find.byKey(const Key('c1'))).dx, greaterThan(0));
      expect(tester.getTopLeft(find.byKey(const Key('c0'))).dx, lessThan(0));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('c0')), findsNothing);
      await tester.pumpWidget(app(0));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getTopLeft(find.byKey(const Key('c0'))).dx, lessThan(0));
      await tester.pumpAndSettle();
    });
  });

  group('B7 AuroraSearchPage', () {
    testWidgets('fades in and rises, settled by 300 ms', (tester) async {
      final nav = await _pumpApp(tester);
      await _push(
        tester,
        nav,
        AuroraSearchPage<void>(child: _box(_page, Colors.red)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(_pageTopLeft(tester).dy, greaterThan(0));
      await tester.pump(const Duration(milliseconds: 201));
      expect(_pageTopLeft(tester), Offset.zero);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('B6 tabs', () {
    Widget stack(int index) => MaterialApp(
      home: AuroraTabStack(
        currentIndex: index,
        children: const [_Counter(Key('t0')), _Counter(Key('t1'))],
      ),
    );

    testWidgets('inactive branches keep state and mute tickers', (
      tester,
    ) async {
      await tester.pumpWidget(stack(0));
      await tester.tap(find.byKey(const Key('t0')));
      await tester.pump();
      expect(find.text('1', skipOffstage: false), findsOneWidget);
      await tester.pumpWidget(stack(1));
      await tester.pump(const Duration(milliseconds: 100));
      // The hidden branch is off stage and its ticker is muted.
      expect(find.byKey(const Key('t0')), findsNothing);
      final ticker = tester.state<_CounterState>(
        find.byKey(const Key('t0'), skipOffstage: false),
      );
      expect(ticker.tickerEnabled, isFalse);
      await tester.pumpWidget(stack(0));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('1'), findsOneWidget);
      expect(
        tester.state<_CounterState>(find.byKey(const Key('t0'))).tickerEnabled,
        isTrue,
      );
    });

    testWidgets('the incoming branch fades in with a rise, then rests', (
      tester,
    ) async {
      await tester.pumpWidget(stack(0));
      await tester.pumpWidget(stack(1));
      await tester.pump(const Duration(milliseconds: 20));
      final top = tester.getTopLeft(find.byKey(const Key('t1'))).dy;
      expect(top, greaterThan(0));
      expect(
        tester.getTopLeft(find.byKey(const Key('t1'))).dx,
        0,
        reason: 'no slide',
      );
      await tester.pump(const Duration(milliseconds: 181));
      expect(tester.getTopLeft(find.byKey(const Key('t1'))), Offset.zero);
    });

    testWidgets('haptic fires once per real tab change, not on re-tap', (
      tester,
    ) async {
      final recorder = recordHaptics();
      var t = Duration.zero;
      AuroraHaptics.debugNow = () => t;
      final taps = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.bottomCenter,
            child: AppTabBar(currentIndex: 0, onTap: taps.add),
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Home'));
      expect(recorder.played, isEmpty);
      t += const Duration(milliseconds: 100);
      await tester.tap(find.bySemanticsLabel('Docs'));
      expect(recorder.played, [HapticMoment.selection]);
      expect(taps, [0, 1]);
    });
  });
}

class _Counter extends StatefulWidget {
  const _Counter(Key key) : super(key: key);

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter>
    with SingleTickerProviderStateMixin {
  int n = 0;
  late final Ticker _ticker = createTicker((_) {});
  bool get tickerEnabled => _ticker.muted == false;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => setState(() => n++),
    child: Container(
      color: Colors.white,
      alignment: Alignment.center,
      child: Text('$n'),
    ),
  );
}
