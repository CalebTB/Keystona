import 'package:intl/intl.dart';

import '../item_done_copy.dart';
import '../../maintenance/services/task_format.dart';
import 'item_completion.dart';
import 'item_service_entry.dart';
import 'item_tasks.dart';

/// One row of the Done tab: a finished task or a service-log entry.
sealed class ItemDoneRow {
  const ItemDoneRow();

  /// Stable across rebuilds.
  String get key;

  /// The day it happened.
  DateTime get date;

  /// Dollars; null when none was recorded.
  double? get cost;
}

/// A finished occurrence of one of the item's tasks.
class ItemDoneTask extends ItemDoneRow {
  const ItemDoneTask(this.completion);

  final ItemCompletion completion;

  @override
  String get key => 'task:${completion.id}';

  @override
  DateTime get date => completion.completedOn;

  @override
  double? get cost => completion.cost;
}

/// A repair, service, install or purchase from `item_service_log`.
class ItemDoneService extends ItemDoneRow {
  const ItemDoneService(this.entry);

  final ItemServiceEntry entry;

  @override
  String get key => 'log:${entry.id}';

  @override
  DateTime get date => entry.serviceDate;

  @override
  double? get cost => entry.cost;
}

/// The Done tab's rows plus what is still loading or failed.
class ItemDoneFeedState {
  const ItemDoneFeedState({
    this.rows = const [],
    this.loading = false,
    this.tasksFailed = false,
    this.logFailed = false,
  });

  /// Both sources merged, newest first. Holds the source that did load when
  /// the other failed.
  final List<ItemDoneRow> rows;

  /// A source has neither data nor an error yet.
  final bool loading;
  final bool tasksFailed;
  final bool logFailed;

  /// A source failed and there is nothing from the other to show.
  bool get failed => (tasksFailed || logFailed) && rows.isEmpty;

  /// A source failed but the other has rows: show them with a notice.
  bool get partial => (tasksFailed || logFailed) && rows.isNotEmpty;

  /// Both loaded and both are empty.
  bool get empty => !loading && !tasksFailed && !logFailed && rows.isEmpty;
}

/// Pure merge of an item's finished tasks and its service log.
abstract final class ItemDoneFeed {
  /// Newest first. On the same day a finished task comes before a log entry
  /// and ties inside one source keep their given order.
  static List<ItemDoneRow> merge(
    Iterable<ItemCompletion> completions,
    Iterable<ItemServiceEntry> entries,
  ) {
    final rows = <ItemDoneRow>[
      for (final c in completions) ItemDoneTask(c),
      for (final e in entries) ItemDoneService(e),
    ];
    // List.sort is not stable: sort by index to keep source order on ties.
    final indexed = [for (var i = 0; i < rows.length; i++) (i, rows[i])]
      ..sort((a, b) {
        final byDate = b.$2.date.compareTo(a.$2.date);
        return byDate != 0 ? byDate : a.$1.compareTo(b.$1);
      });
    return [for (final r in indexed) r.$2];
  }

  /// Totals across both sources. Null when there are no rows.
  static ItemDoneSummary? summary(List<ItemDoneRow> rows) {
    if (rows.isEmpty) return null;
    var spent = 0.0;
    var oldest = rows.first.date;
    for (final r in rows) {
      spent += r.cost ?? 0;
      if (r.date.isBefore(oldest)) oldest = r.date;
    }
    return ItemDoneSummary(
      spent: spent,
      times: rows.length,
      sinceYear: oldest.year,
    );
  }

  /// "SERVICE · FEB 2025 · SUMMIT HEATING & AIR" for a log entry.
  static String serviceMeta(ItemServiceEntry e, DateTime today) {
    final date = e.serviceDate.year == today.year
        ? DateFormat.MMMd().format(e.serviceDate)
        : DateFormat.yMMM().format(e.serviceDate);
    final provider = e.provider?.trim();
    return [
      ItemDoneCopy.kind(e.kind),
      date,
      if (provider != null && provider.isNotEmpty) provider,
    ].join(' · ').toUpperCase();
  }

  /// "$22" for a cost, null when none.
  static String? costLabel(double? cost) =>
      cost == null ? null : TaskFormat.money(cost);
}
