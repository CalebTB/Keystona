import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/models/home_task.dart';
import 'package:keystona/features/home/providers/home_provider.dart';
import 'package:keystona/features/home/providers/home_user_provider.dart';
import 'package:keystona/features/home/widgets/healthy/do_this_next_section.dart';
import 'package:keystona/features/home/widgets/overdue/health_pip.dart';
import 'package:keystona/features/home/widgets/overdue/overdue_card.dart';

import '../../support/home_fixtures.dart';

class _FakeHome extends HomeNotifier {
  _FakeHome(this.snapshot);

  final HomeSnapshot snapshot;
  final List<String> done = [];

  @override
  Future<HomeSnapshot> build() async => snapshot;

  @override
  Future<HomeMarkDoneOutcome> markDone(String taskId) async {
    done.add(taskId);
    return HomeMarkDoneOutcome(
      taskId: taskId,
      completedOn: snapshot.now,
      previous: snapshot,
      queued: false,
    );
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget body, {
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(390, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: body)),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  final tasks = HomeFixtures.needsAttention().overdue;
  final now = HomeFixtures.needsAttention().now;

  OverdueCard card(List<HomeTask> list, List<String> writes) => OverdueCard(
    tasks: list,
    today: now,
    onMarkDone: (t) async => writes.add(t.id),
    onSnooze: (_) {},
    onOpen: (_) {},
    onMenu: (_) {},
    onReviewAll: () {},
  );

  group('C1 2 to 1: the fold plays before the card is swapped', () {
    testWidgets('with two overdue the write waits for the fold', (
      tester,
    ) async {
      final writes = <String>[];
      await _pump(tester, card(tasks.take(2).toList(), writes));
      await tester.tap(find.text('Mark done'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(writes, isEmpty, reason: 'writing now would swap the card');
      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(writes, [tasks.first.id], reason: 'written after the fold');
    });

    testWidgets('with three overdue the write still starts with the pip', (
      tester,
    ) async {
      final writes = <String>[];
      await _pump(tester, card(tasks, writes));
      await tester.tap(find.text('Mark done'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(writes, [tasks.first.id]);
    });
  });

  testWidgets('C1 Do this next: Mark done flies the pip', (tester) async {
    final s = HomeFixtures.needsAttention();
    final home = _FakeHome(s);
    final target = GlobalKey();
    HealthPipTarget.register(target);
    addTearDown(() => HealthPipTarget.unregister(target));
    await _pump(
      tester,
      Column(
        children: [
          SizedBox(key: target, width: 40, height: 40),
          DoThisNextSection(
            task: tasks.first,
            today: now,
            online: true,
            onMore: () {},
          ),
        ],
      ),
      overrides: [
        homeProvider.overrideWith(() => home),
        homeUserIdProvider.overrideWith((ref) => 'user-a'),
      ],
    );
    bool flying() => find
        .byWidgetPredicate((w) => w.runtimeType.toString() == '_PipFlight')
        .evaluate()
        .isNotEmpty;
    expect(flying(), isFalse);
    await tester.tap(find.text('Mark done'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(flying(), isTrue);
    expect(home.done, [tasks.first.id]);
    await tester.pump(const Duration(milliseconds: 800));
    expect(flying(), isFalse, reason: 'the pip landed and left');
  });
}
