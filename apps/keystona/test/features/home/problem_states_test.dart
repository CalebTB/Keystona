import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/providers/home_provider.dart';
import 'package:keystona/features/home/providers/home_session_provider.dart';
import 'package:keystona/features/home/providers/home_snapshot_overlay.dart';
import 'package:keystona/features/home/providers/home_user_provider.dart';
import 'package:keystona/features/home/widgets/away/home_returning_body.dart';
import 'package:keystona/features/home/widgets/overdue/home_at_risk_body.dart';
import 'package:keystona/features/home/widgets/overdue/home_needs_attention_body.dart';
import 'package:keystona/features/home/widgets/overdue/overdue_row.dart';

import '../../support/home_fixtures.dart';
import '../../support/responsive_harness.dart';

/// A Home notifier that serves [snapshot] and records Mark done.
class _FakeHome extends HomeNotifier {
  _FakeHome(this.snapshot, {this.live, this.fail = false});

  final HomeSnapshot snapshot;
  final List<String> done = [];

  /// When set, a successful write drops the task from it (what the real
  /// notifier does to the snapshot the screen watches).
  final ValueNotifier<HomeSnapshot>? live;
  final bool fail;

  @override
  Future<HomeSnapshot> build() async => snapshot;

  @override
  Future<HomeMarkDoneOutcome> markDone(String taskId) async {
    done.add(taskId);
    if (fail) throw StateError('write failed');
    final live = this.live;
    if (live != null) {
      live.value = HomeSnapshotOverlay.withoutTask(
        live.value,
        taskId,
        snapshot.now,
      );
    }
    return HomeMarkDoneOutcome(
      taskId: taskId,
      completedOn: snapshot.now,
      previous: snapshot,
      queued: false,
    );
  }
}

List<Override> _overrides(_FakeHome home) => [
  homeProvider.overrideWith(() => home),
  homeUserIdProvider.overrideWith((ref) => 'user-a'),
];

Widget _page(Widget body) => Scaffold(
  body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: body),
);

/// Pumps [body] with a router, so Catch up and row taps can navigate.
Future<ProviderContainer> _pump(
  WidgetTester tester,
  Widget body,
  _FakeHome home,
) async {
  tester.view.physicalSize = const Size(390, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => _page(body)),
      GoRoute(path: '/maintenance', builder: (_, _) => const Text('TASKS TAB')),
    ],
  );
  final scope = ProviderScope(
    overrides: _overrides(home),
    child: MaterialApp.router(routerConfig: router),
  );
  await tester.pumpWidget(scope);
  await tester.pump();
  return ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
}

void main() {
  final needs = HomeFixtures.needsAttention();
  final risk = HomeFixtures.atRisk();
  final back = HomeFixtures.returning();

  Widget Function(Widget) scopeFor(HomeSnapshot s) =>
      (app) => ProviderScope(overrides: _overrides(_FakeHome(s)), child: app);

  group('responsive', () {
    testResponsive(
      'needs attention',
      () => _page(HomeNeedsAttentionBody(snapshot: needs)),
      wrap: scopeFor(needs),
    );
    testResponsive(
      'at risk',
      () => _page(HomeAtRiskBody(snapshot: risk)),
      wrap: scopeFor(risk),
    );
    testResponsive(
      'returning',
      () => _page(HomeReturningBody(snapshot: back)),
      wrap: scopeFor(back),
    );
  });

  group('needs attention', () {
    testWidgets('overdue card: copy and positions', (tester) async {
      await _pump(
        tester,
        HomeNeedsAttentionBody(snapshot: needs),
        _FakeHome(needs),
      );
      expect(find.text('3 OVERDUE'), findsOneWidget);
      expect(find.text('6 DAYS OVERDUE'), findsOneWidget);
      expect(find.text('Review all 3 overdue'), findsOneWidget);
      expect(find.textContaining('Quick wins'), findsNothing);

      final done = tester.getRect(find.text('Mark done'));
      final snooze = tester.getRect(find.text('Snooze'));
      expect(done.right, lessThan(snooze.left), reason: 'Mark done is left');
      final snoozeButton = tester.getRect(
        find
            .ancestor(of: find.text('Snooze'), matching: find.byType(Container))
            .first,
      );
      expect(snoozeButton.right, greaterThan(300), reason: 'Snooze at right');
      expect(tester.getSize(find.text('Mark done')).height, greaterThan(0));
    });

    testWidgets('compact rows show days at the right edge', (tester) async {
      await _pump(
        tester,
        HomeNeedsAttentionBody(snapshot: needs),
        _FakeHome(needs),
      );
      final row = find.byType(OverdueRow).first;
      final days = tester.getRect(
        find.descendant(of: row, matching: find.text('4 DAYS')),
      );
      final title = tester.getRect(
        find.descendant(
          of: row,
          matching: find.text('Replace HVAC air filter'),
        ),
      );
      expect(days.left, greaterThan(title.right));
      expect(days.right, greaterThan(300));
    });

    testWidgets('banner x sits at the right edge and is 44 pt', (tester) async {
      final container = await _pump(
        tester,
        HomeNeedsAttentionBody(snapshot: needs),
        _FakeHome(needs),
      );
      final close = find.byIcon(Icons.close_rounded);
      expect(close, findsOneWidget);
      expect(tester.getRect(close).right, greaterThan(340));
      final target = tester.getSize(
        find.ancestor(of: close, matching: find.byType(SizedBox)).first,
      );
      expect(target.width, greaterThanOrEqualTo(44));
      expect(target.height, greaterThanOrEqualTo(44));

      await tester.tap(close);
      await tester.pump();
      expect(find.byIcon(Icons.close_rounded), findsNothing);
      expect(
        container.read(homeSessionProvider).hiddenBannerIds,
        contains(needs.banners.first.id),
      );
    });

    Widget liveBody(ValueNotifier<HomeSnapshot> live) => ValueListenableBuilder(
      valueListenable: live,
      builder: (_, s, _) => HomeNeedsAttentionBody(snapshot: s),
    );

    testWidgets(
      'C1 Mark done: check and strike, then the write, then the fold',
      (tester) async {
        final live = ValueNotifier(needs);
        final home = _FakeHome(needs, live: live);
        await _pump(tester, liveBody(live), home);

        await tester.tap(find.text('Mark done'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Done'), findsOneWidget, reason: 'the check');
        expect(home.done, isEmpty, reason: 'the pip has not left yet');

        await tester.pump(const Duration(milliseconds: 300));
        expect(home.done, [
          't-gutters',
        ], reason: 'the write starts with the pip');
        expect(
          find.text('Done'),
          findsOneWidget,
          reason: 'the done row stays until it folds, though the list moved on',
        );

        await tester.pump(const Duration(milliseconds: 1500));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump();
        expect(find.text('Done'), findsNothing, reason: 'folded away');
        expect(find.text('Marked done'), findsOneWidget);
        expect(find.text('Undo'), findsOneWidget);
      },
    );

    testWidgets('C1 a failed write rolls the row back (S1)', (tester) async {
      final home = _FakeHome(needs, fail: true);
      await _pump(tester, HomeNeedsAttentionBody(snapshot: needs), home);

      await tester.tap(find.text('Mark done'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(home.done, ['t-gutters']);
      expect(find.text('Mark done'), findsOneWidget, reason: 'row is back');
      expect(find.text('Done'), findsNothing);
      expect(find.text('Marked done'), findsNothing);
    });
  });

  group('at risk', () {
    testWidgets(
      'quick wins, more overdue, one solid coral button, two banners',
      (tester) async {
        await _pump(tester, HomeAtRiskBody(snapshot: risk), _FakeHome(risk));
        expect(find.text('8 OVERDUE'), findsOneWidget);
        expect(find.text('+ 5 MORE OVERDUE'), findsOneWidget);
        expect(
          find.textContaining('Quick wins:', findRichText: true),
          findsOneWidget,
        );
        expect(find.text('Review all 8 overdue'), findsOneWidget);
        expect(find.byIcon(Icons.close_rounded), findsNWidgets(2));
        expect(find.text('41 DAYS OVERDUE'), findsOneWidget);
      },
    );
  });

  group('returning', () {
    testWidgets('away list, no overdue card, catch up once per session', (
      tester,
    ) async {
      final container = await _pump(
        tester,
        HomeReturningBody(snapshot: back),
        _FakeHome(back),
      );
      expect(find.text('WHILE YOU WERE AWAY · OCT 4 → DEC 12'), findsOneWidget);
      expect(find.text('NEW'), findsOneWidget);
      expect(find.text('41 DAYS'), findsOneWidget);
      expect(find.text('ENDED'), findsOneWidget);
      expect(find.text('DONE'), findsOneWidget);
      expect(find.text('Mark done'), findsNothing);
      expect(find.textContaining('OVERDUE'), findsNothing);

      final trailing = tester.getRect(find.text('41 DAYS'));
      expect(trailing.right, greaterThan(340));
      final catchUp = find.text('Catch up on 3 tasks');
      expect(catchUp, findsOneWidget);
      expect(tester.getRect(catchUp).center.dx, closeTo(195, 20));

      await tester.tap(catchUp);
      await tester.pumpAndSettle();
      expect(container.read(homeSessionProvider).awaySeen, isTrue);
      expect(find.text('TASKS TAB'), findsOneWidget);
    });
  });
}
