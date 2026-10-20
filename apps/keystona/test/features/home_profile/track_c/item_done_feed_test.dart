import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/home_profile/models/item_completion.dart';
import 'package:keystona/features/home_profile/models/item_done_feed.dart';
import 'package:keystona/features/home_profile/models/item_ref.dart';
import 'package:keystona/features/home_profile/models/item_service_entry.dart';
import 'package:keystona/features/home_profile/providers/item_done_feed_provider.dart';

const ItemRef furnace = ItemRef.system('fu');

ItemCompletion done(String id, DateTime on, {double? cost}) =>
    ItemCompletion(id: id, taskName: 'Task $id', completedOn: on, cost: cost);

ItemServiceEntry log(
  String id,
  DateTime on, {
  ServiceKind kind = ServiceKind.service,
  double? cost,
  String? provider,
  bool warranty = false,
}) => ItemServiceEntry(
  id: id,
  item: furnace,
  kind: kind,
  serviceDate: on,
  title: 'Entry $id',
  cost: cost,
  provider: provider,
  underWarranty: warranty,
);

void main() {
  group('ItemDoneFeed.merge', () {
    test('interleaves both sources newest first', () {
      final rows = ItemDoneFeed.merge(
        [done('a', DateTime(2026, 7, 6)), done('b', DateTime(2025, 10, 5))],
        [log('x', DateTime(2026, 2, 1)), log('y', DateTime(2026, 8, 1))],
      );
      expect([for (final r in rows) r.key], [
        'log:y',
        'task:a',
        'log:x',
        'task:b',
      ]);
    });

    test('on the same day a finished task precedes a log entry', () {
      final day = DateTime(2026, 3, 3);
      final rows = ItemDoneFeed.merge([done('a', day)], [log('x', day)]);
      expect([for (final r in rows) r.key], ['task:a', 'log:x']);
    });

    test('ties inside one source keep their order', () {
      final day = DateTime(2026, 3, 3);
      final rows = ItemDoneFeed.merge(
        [done('a', day), done('b', day)],
        [log('x', day), log('y', day)],
      );
      expect([for (final r in rows) r.key], [
        'task:a',
        'task:b',
        'log:x',
        'log:y',
      ]);
    });

    test('empty sources give an empty feed and no summary', () {
      final rows = ItemDoneFeed.merge(const [], const []);
      expect(rows, isEmpty);
      expect(ItemDoneFeed.summary(rows), isNull);
    });
  });

  group('ItemDoneFeed.summary', () {
    test('totals cost and count across both sources, since the oldest year', () {
      final rows = ItemDoneFeed.merge(
        [
          done('a', DateTime(2026, 7, 6), cost: 22),
          done('b', DateTime(2026, 3, 30)),
        ],
        [
          log('x', DateTime(2025, 2, 1), cost: 210, warranty: true),
          log('y', DateTime(2026, 5, 1), cost: 100),
        ],
      );
      final s = ItemDoneFeed.summary(rows)!;
      expect(s.spentLabel, '\$332');
      expect(s.times, 4);
      expect(s.caption, 'SPENT ON UPKEEP SINCE 2025 · 4 TIMES');
    });
  });

  group('labels', () {
    test('a log row leads with its kind, then date and provider', () {
      final today = DateTime(2026, 10, 4);
      expect(
        ItemDoneFeed.serviceMeta(
          log('x', DateTime(2026, 2, 1), kind: ServiceKind.repair, provider: 'Summit'),
          today,
        ),
        'REPAIR · FEB 1 · SUMMIT',
      );
      expect(
        ItemDoneFeed.serviceMeta(
          log('x', DateTime(2025, 2, 1), kind: ServiceKind.installed),
          today,
        ),
        'INSTALLED · FEB 2025',
      );
    });
  });

  group('combineDoneSources', () {
    final one = [done('a', DateTime(2026, 7, 6), cost: 5)];
    final entries = [log('x', DateTime(2026, 8, 1))];

    test('is loading until both have data', () {
      final s = combineDoneSources(AsyncData(one), const AsyncLoading());
      expect(s.loading, isTrue);
      expect(s.empty, isFalse);
    });

    test('shows the source that loaded when the other failed', () {
      final s = combineDoneSources(
        AsyncData(one),
        AsyncError(StateError('x'), StackTrace.empty),
      );
      expect(s.partial, isTrue);
      expect(s.logFailed, isTrue);
      expect(s.tasksFailed, isFalse);
      expect(s.rows.single.key, 'task:a');
    });

    test('a failed source with nothing from the other is a failure', () {
      final s = combineDoneSources(
        AsyncError(StateError('x'), StackTrace.empty),
        const AsyncData([]),
      );
      expect(s.failed, isTrue);
      expect(s.partial, isFalse);
    });

    test('both failing is a failure', () {
      final s = combineDoneSources(
        AsyncError(StateError('x'), StackTrace.empty),
        AsyncError(StateError('y'), StackTrace.empty),
      );
      expect(s.failed, isTrue);
    });

    test('is empty only when both are empty', () {
      expect(
        combineDoneSources(const AsyncData([]), const AsyncData([])).empty,
        isTrue,
      );
      expect(combineDoneSources(const AsyncData([]), AsyncData(entries)).empty, isFalse);
    });
  });
}
