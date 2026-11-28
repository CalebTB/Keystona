import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/routes/aurora_card_page.dart';

const _page = Key('page');
const _size = Size(400, 800);
const _origin = Rect.fromLTWH(20, 300, 160, 100);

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
      home: const ColoredBox(color: Colors.white, child: SizedBox.expand()),
    ),
  );
  final nav = tester.state<NavigatorState>(find.byType(Navigator));
  nav.push(
    AuroraCardPage<void>(
      origin: _origin,
      child: const ColoredBox(
        key: _page,
        color: Colors.red,
        child: SizedBox.expand(),
      ),
    ).createRoute(nav.context),
  );
  await tester.pumpAndSettle();
  return nav;
}

Rect _rect(WidgetTester tester) => tester.getRect(
  find.ancestor(of: find.byKey(_page), matching: find.byType(ClipRRect)).first,
);

void main() {
  for (final reduce in [false, true]) {
    group('B2 edge swipe (reduceMotion: $reduce)', () {
      testWidgets('a slow drag tracks the finger and springs back on release', (
        tester,
      ) async {
        final nav = await _pumpApp(tester, reduce: reduce);
        final g = await tester.startGesture(const Offset(2, 400));
        // 40% of the width, in small steps with time between them.
        for (var i = 0; i < 16; i++) {
          await g.moveBy(const Offset(10, 0));
          await tester.pump(const Duration(milliseconds: 40));
        }
        await tester.pump();
        if (!reduce) {
          // Progress ~ 1 - 160/400 = 0.6 of the way from card to full page.
          final r = _rect(tester);
          expect(r.width, lessThan(_size.width * 0.9));
          expect(r.width, greaterThan(_origin.width));
          expect(
            r.width,
            closeTo(_origin.width + (_size.width - _origin.width) * 0.6, 40),
          );
        } else {
          final fade = tester.widget<FadeTransition>(
            find
                .ancestor(
                  of: find.byKey(_page),
                  matching: find.byType(FadeTransition),
                )
                .first,
          );
          expect(fade.opacity.value, closeTo(0.6, 0.1));
        }
        await g.up();
        await tester.pumpAndSettle();
        expect(find.byKey(_page), findsOneWidget);
        expect(nav.canPop(), isTrue);
        if (!reduce) {
          final r = _rect(tester);
          expect(r.width, closeTo(_size.width, 0.5));
          expect(r.height, closeTo(_size.height, 0.5));
          expect(r.topLeft.distance, lessThan(0.5));
        }
      });

      testWidgets('a slow drag past halfway pops the route', (tester) async {
        final nav = await _pumpApp(tester, reduce: reduce);
        final g = await tester.startGesture(const Offset(2, 400));
        for (var i = 0; i < 25; i++) {
          await g.moveBy(const Offset(10, 0));
          await tester.pump(const Duration(milliseconds: 40));
        }
        await tester.pump(const Duration(milliseconds: 400));
        await g.up();
        await tester.pumpAndSettle();
        expect(find.byKey(_page), findsNothing);
        expect(nav.canPop(), isFalse);
      });

      testWidgets('a quick fling pops the route', (tester) async {
        final nav = await _pumpApp(tester, reduce: reduce);
        await tester.flingFrom(
          const Offset(2, 400),
          const Offset(120, 0),
          1500,
        );
        await tester.pumpAndSettle();
        expect(find.byKey(_page), findsNothing);
        expect(nav.canPop(), isFalse);
      });
    });
  }
}
