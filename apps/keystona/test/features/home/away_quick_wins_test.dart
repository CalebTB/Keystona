import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/models/home_task.dart';
import 'package:keystona/features/home/services/away_service.dart';
import 'package:keystona/features/home/services/quick_wins_service.dart';

import '../../support/home_fixtures.dart';

void main() {
  group('AwayService', () {
    final r = HomeFixtures.returning();
    final items = AwayService.build(
      lastOpen: DateTime(2026, 10, 4),
      now: r.now,
      overdue: r.overdue,
      warranties: [
        AwayWarranty(
          id: 'w',
          name: 'Washer',
          brand: 'Halden',
          endedOn: DateTime(2026, 12, 9),
        ),
        AwayWarranty(id: 'old', name: 'Dryer', endedOn: DateTime(2026, 9, 1)),
      ],
      projects: [
        AwayProject(
          id: 'p',
          name: 'Bath renovation',
          endedOn: DateTime(2026, 11, 6),
          spent: 14120,
          budget: 14500,
        ),
      ],
    );

    test('tasks, then warranties, then projects, kit copy', () {
      expect(items.map((i) => i.kind), [
        AwayKind.task,
        AwayKind.task,
        AwayKind.task,
        AwayKind.warranty,
        AwayKind.project,
      ]);
      expect(items[0].title, 'Clean gutters & downspouts');
      expect(items[0].detail, 'CAME DUE NOV 1 · 45 MIN');
      expect(items[0].trailing, '41 DAYS');
      expect(items[1].trailing, '35 DAYS');
      expect(items[3].title, 'Washer warranty ended');
      expect(items[3].detail, 'DEC 9 · HALDEN · NOTHING TO DO');
      expect(items[3].trailing, 'ENDED');
      expect(items[4].title, 'Bath renovation finished');
      expect(items[4].detail, 'NOV 6 · \$14,120 OF \$14,500 · ON BUDGET');
      expect(items[4].trailing, 'DONE');
    });

    test('anything before the last open is left out', () {
      expect(items.any((i) => i.id == 'old'), isFalse);
    });

    test('over budget and a missing brand', () {
      final over = AwayService.build(
        lastOpen: DateTime(2026, 10, 4),
        now: r.now,
        overdue: const [],
        warranties: [
          AwayWarranty(id: 'w', name: 'Washer', endedOn: DateTime(2026, 12, 9)),
        ],
        projects: [
          AwayProject(
            id: 'p',
            name: 'Deck',
            endedOn: DateTime(2026, 11, 6),
            spent: 5200,
            budget: 5000,
          ),
        ],
      );
      expect(over[0].detail, 'DEC 9 · NOTHING TO DO');
      expect(over[1].detail, 'NOV 6 · \$5,200 OF \$5,000 · OVER BUDGET');
    });

    test('range and catch-up labels', () {
      expect(
        AwayService.rangeLabel(DateTime(2026, 10, 4), r.now),
        'OCT 4 → DEC 12',
      );
      expect(AwayService.taskCount(items), 3);
      expect(AwayService.catchUpLabel(items), 'Catch up on 3 tasks');
    });

    test('capped at five rows', () {
      final many = [
        for (var i = 0; i < 9; i++)
          HomeTask(id: 't$i', name: 'T$i', dueDate: DateTime(2026, 11, 1 + i)),
      ];
      expect(
        AwayService.build(
          lastOpen: DateTime(2026, 10, 4),
          now: r.now,
          overdue: many,
        ),
        hasLength(AwayService.maxRows),
      );
    });
  });

  group('QuickWinsService', () {
    final risk = HomeFixtures.atRisk();

    test('the three shortest take 35 minutes', () {
      final wins = QuickWinsService.build(risk.overdue, risk.score)!;
      expect(wins.tasks.map((t) => t.estimatedMinutes), [2, 10, 10]);
      expect(wins.totalMinutes, 22);
      expect(
        wins.sentence,
        'the 3 shortest take 22 minutes together and get you back above 50.',
      );
    });

    test('kit numbers: 15 + 10 + 10 = 35', () {
      final overdue = [
        for (final (i, m) in [45, 15, 10, 10, 30, 60].indexed)
          HomeTask(
            id: 'm$i',
            name: 'T$i',
            dueDate: DateTime(2026, 10, 1),
            estimatedMinutes: m,
          ),
      ];
      final wins = QuickWinsService.build(
        overdue,
        const HomeScore(composite: 34, withheld: false),
      )!;
      expect(wins.totalMinutes, 35);
    });

    test('no card under four overdue tasks', () {
      expect(
        QuickWinsService.build(risk.overdue.take(3).toList(), risk.score),
        isNull,
      );
    });

    test('tasks without minutes are skipped; too few timed tasks, no card', () {
      final untimed = [
        for (var i = 0; i < 6; i++)
          HomeTask(id: 'u$i', name: 'U$i', dueDate: DateTime(2026, 10, 1)),
      ];
      expect(QuickWinsService.build(untimed, risk.score), isNull);
    });

    test('no "back above 50" promise when the score is already there', () {
      final wins = QuickWinsService.build(
        risk.overdue,
        const HomeScore(composite: 55, withheld: false),
      )!;
      expect(wins.recoversAbove, isNull);
      expect(wins.sentence, endsWith('together.'));
    });
  });
}
