import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/maintenance/models/maintenance_task.dart';
import 'package:keystona/features/maintenance/models/task_schedule.dart';
import 'package:keystona/features/maintenance/providers/maintenance_tasks_provider.dart';

import 'tasks_test_support.dart';

MaintenanceTask _t(RecurrenceType r, DateTime due, {int? years}) =>
    task('t', 'Task', due: due, recurrence: r, intervalYears: years);

void main() {
  group('TaskSchedule.nextAfterCompletion', () {
    // Each case: recurrence, due, early, on time, late, and their next dates.
    final cases = <(RecurrenceType, DateTime, DateTime, DateTime, DateTime)>[
      (
        RecurrenceType.weekly,
        DateTime(2026, 12, 10),
        DateTime(2026, 12, 8),
        DateTime(2026, 12, 15), // late
        DateTime(2026, 12, 22),
      ),
      (
        RecurrenceType.monthly,
        DateTime(2026, 12, 26),
        DateTime(2026, 11, 26),
        DateTime(2027, 1, 5), // late
        DateTime(2027, 2, 5),
      ),
      (
        RecurrenceType.quarterly,
        DateTime(2027, 1, 15),
        DateTime(2026, 12, 1),
        DateTime(2027, 2, 1), // late
        DateTime(2027, 5, 1),
      ),
      (
        RecurrenceType.annual,
        DateTime(2027, 3, 1),
        DateTime(2027, 2, 1),
        DateTime(2027, 4, 1), // late
        DateTime(2028, 4, 1),
      ),
    ];

    for (final (r, due, early, late, lateNext) in cases) {
      test('${r.name}: early and on time add the interval to the due date', () {
        final t = _t(r, due);
        final expected = TaskSchedule.nextDate(t, base: due);
        expect(TaskSchedule.nextAfterCompletion(t, early), expected);
        expect(TaskSchedule.nextAfterCompletion(t, due), expected);
        expect(expected.isAfter(due), isTrue);
      });
      test('${r.name}: late adds the interval to the completion date', () {
        final t = _t(r, due);
        expect(TaskSchedule.nextAfterCompletion(t, late), lateNext);
      });
    }

    test('biweekly and biannual follow the same rule', () {
      final b = _t(RecurrenceType.biweekly, DateTime(2026, 12, 1));
      expect(
        TaskSchedule.nextAfterCompletion(b, DateTime(2026, 11, 30)),
        DateTime(2026, 12, 15),
      );
      final h = _t(RecurrenceType.biannual, DateTime(2026, 12, 1));
      expect(
        TaskSchedule.nextAfterCompletion(h, DateTime(2026, 12, 20)),
        DateTime(2027, 6, 20),
      );
    });

    test(
      'a monthly task done a month early still moves (the reported bug)',
      () {
        final t = _t(RecurrenceType.monthly, DateTime(2026, 12, 26));
        expect(
          TaskSchedule.nextAfterCompletion(t, DateTime(2026, 11, 26)),
          DateTime(2027, 1, 26),
        );
      },
    );

    test('annual honours "every N years"', () {
      final t = _t(RecurrenceType.annual, DateTime(2026, 12, 1), years: 3);
      expect(
        TaskSchedule.nextAfterCompletion(t, DateTime(2026, 11, 1)),
        DateTime(2029, 12, 1),
      );
    });

    test('rolledForward uses it', () {
      final t = _t(RecurrenceType.monthly, DateTime(2026, 12, 26));
      expect(
        MaintenanceTasksNotifier.rolledForward(
          t,
          DateTime(2026, 11, 26),
        ).dueDate,
        DateTime(2027, 1, 26),
      );
    });
  });

  group('month ends clamp instead of overflowing', () {
    test('Jan 31 monthly is Feb 28, and Feb 29 in a leap year', () {
      expect(
        TaskSchedule.nextDate(
          _t(RecurrenceType.monthly, DateTime(2027, 1, 31)),
        ),
        DateTime(2027, 2, 28),
      );
      expect(
        TaskSchedule.nextDate(
          _t(RecurrenceType.monthly, DateTime(2028, 1, 31)),
        ),
        DateTime(2028, 2, 29),
      );
    });
    test('Aug 31 quarterly is Nov 30; Aug 31 biannual is Feb 28', () {
      expect(
        TaskSchedule.nextDate(
          _t(RecurrenceType.quarterly, DateTime(2026, 8, 31)),
        ),
        DateTime(2026, 11, 30),
      );
      expect(
        TaskSchedule.nextDate(
          _t(RecurrenceType.biannual, DateTime(2026, 8, 31)),
        ),
        DateTime(2027, 2, 28),
      );
    });
    test('Feb 29 annual is Feb 28 the next year', () {
      expect(
        TaskSchedule.nextDate(_t(RecurrenceType.annual, DateTime(2028, 2, 29))),
        DateTime(2029, 2, 28),
      );
    });
    test('a recurrence override ignores the task interval', () {
      final t = _t(RecurrenceType.annual, DateTime(2026, 12, 1), years: 3);
      expect(
        TaskSchedule.nextDate(t, recurrence: RecurrenceType.annual),
        DateTime(2027, 12, 1),
      );
    });
  });
}
