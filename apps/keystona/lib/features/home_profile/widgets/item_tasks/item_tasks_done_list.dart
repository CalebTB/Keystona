import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../item_copy.dart';
import '../../models/item_done_feed.dart';
import '../../models/item_service_entry.dart';
import '../../models/item_tasks.dart';
import 'item_done_partial_notice.dart';
import 'item_done_summary_card.dart';
import 'item_done_tile.dart';

/// The "Done" tab: the total, then finished tasks and service-log entries as
/// one list (newest first) and, when there are more than [cap], the
/// "+ 7 EARLIER · BACK TO MAR 2021" link that shows the rest.
class ItemTasksDoneList extends StatelessWidget {
  const ItemTasksDoneList({
    super.key,
    required this.rows,
    required this.today,
    required this.onSchedule,
    required this.expanded,
    required this.onExpand,
    required this.onOpenEntry,
    this.missing,
    this.onRetryMissing,
  });

  final List<ItemDoneRow> rows;
  final DateTime today;
  final bool onSchedule;
  final bool expanded;
  final VoidCallback onExpand;

  /// Opens a service-log entry for editing.
  final ValueChanged<ItemServiceEntry> onOpenEntry;

  /// What failed to load, when one of the two sources did.
  final String? missing;
  final VoidCallback? onRetryMissing;

  /// Rows shown before the "earlier" link.
  static const int cap = 20;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final shown = expanded ? rows : rows.take(cap).toList();
    final hidden = rows.length - shown.length;
    final summary = ItemDoneFeed.summary(rows);
    final gap = SizedBox(height: a.of(AuroraSpacing.space4));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (missing != null && onRetryMissing != null) ...[
          ItemDonePartialNotice(message: missing!, onRetry: onRetryMissing!),
          gap,
        ],
        if (summary != null)
          ItemDoneSummaryCard(summary: summary, onSchedule: onSchedule),
        gap,
        for (final r in shown) ...[
          _DoneRowTile(row: r, today: today, onOpenEntry: onOpenEntry),
          gap,
        ],
        if (hidden > 0)
          AuroraPressable(
            onTap: onExpand,
            semanticLabel: ItemCopy.earlier(hidden, rows.last.date),
            enforceTouchTarget: true,
            child: Center(
              child: Text(
                ItemCopy.earlier(hidden, rows.last.date),
                textAlign: TextAlign.center,
                style: AuroraType.meta.copyWith(color: AuroraColors.inkHelper),
              ),
            ),
          ),
      ],
    );
  }
}

class _DoneRowTile extends StatelessWidget {
  const _DoneRowTile({
    required this.row,
    required this.today,
    required this.onOpenEntry,
  });

  final ItemDoneRow row;
  final DateTime today;
  final ValueChanged<ItemServiceEntry> onOpenEntry;

  @override
  Widget build(BuildContext context) => switch (row) {
    ItemDoneTask(:final completion) => ItemDoneTile(
      key: ValueKey(row.key),
      title: completion.taskName,
      meta: ItemTasks.doneMeta(completion, today),
      costLabel: ItemDoneFeed.costLabel(completion.cost),
    ),
    ItemDoneService(:final entry) => ItemDoneTile(
      key: ValueKey(row.key),
      title: entry.title,
      meta: ItemDoneFeed.serviceMeta(entry, today),
      costLabel: ItemDoneFeed.costLabel(entry.cost),
      underWarranty: entry.underWarranty,
      onTap: () => onOpenEntry(entry),
    ),
  };
}
