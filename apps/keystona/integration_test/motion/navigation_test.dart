import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:keystona/core/motion/routes/aurora_card_page.dart';
import 'package:keystona/core/motion/routes/aurora_page.dart';
import 'package:keystona/core/motion/routes/card_origin.dart';
import 'package:keystona/core/motion/routes/tab_stack.dart';

/// Motion P1 Track A on a device: push and pop durations, the card growing
/// into its page, and tab switches keeping state. Written, not yet run.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const detail = Key('detail');
  const card = Key('card');

  GoRouter router() => GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          body: Center(
            child: Builder(
              builder: (context) => GestureDetector(
                key: card,
                onTap: () {
                  final box = context.findRenderObject()! as RenderBox;
                  context.push(
                    '/detail',
                    extra: CardOrigin(
                      box.localToGlobal(Offset.zero) & box.size,
                    ),
                  );
                },
                child: const SizedBox(
                  width: 300,
                  height: 100,
                  child: ColoredBox(color: Colors.orange),
                ),
              ),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/detail',
        pageBuilder: (_, state) {
          const child = ColoredBox(
            key: detail,
            color: Colors.teal,
            child: SizedBox.expand(),
          );
          final origin = state.extra;
          return origin is CardOrigin
              ? AuroraCardPage<void>(
                  key: state.pageKey,
                  origin: origin.rect,
                  child: child,
                )
              : AuroraPage<void>(key: state.pageKey, child: child);
        },
      ),
    ],
  );

  testWidgets('a card grows into its page and shrinks back', (tester) async {
    await tester.pumpWidget(MaterialApp.router(routerConfig: router()));
    await tester.tap(find.byKey(card));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 225));
    expect(find.byKey(detail), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 226));
    expect(tester.getSize(find.byKey(detail)).width, greaterThan(300));
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pop();
    await tester.pump(const Duration(milliseconds: 351));
    // On a device the route is removed a frame after its animation ends;
    // the exact 350 ms close is pinned by test/core/motion/routes/.
    await tester.pumpAndSettle();
    expect(find.byKey(detail), findsNothing);
  });

  testWidgets('a tab switch fades in and keeps the other tab alive', (
    tester,
  ) async {
    Widget stack(int i) => MaterialApp(
      home: AuroraTabStack(
        currentIndex: i,
        children: const [Text('one'), Text('two')],
      ),
    );
    await tester.pumpWidget(stack(0));
    await tester.pumpWidget(stack(1));
    await tester.pump(const Duration(milliseconds: 201));
    expect(find.text('two'), findsOneWidget);
    expect(find.text('one'), findsNothing);
    expect(find.text('one', skipOffstage: false), findsOneWidget);
  });
}
