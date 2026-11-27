import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_row_transition.dart';
import '../../../../core/widgets/aurora/aurora_swipe_delete.dart';
import '../../models/reminder_frequency.dart';
import '../../models/reminder_item.dart';
import '../../reminders_copy.dart';
import 'reminder_add_row.dart';
import 'reminder_group_card.dart';
import 'reminder_group_header.dart';
import 'reminder_own_row.dart';

/// "Yours": the reminders the person made (Edit and Delete, or swipe left to
/// delete: B9) and the "Add a reminder" row.
///
/// A reminder that appears (saved, or brought back by Undo) grows in and
/// flashes lime once (B4); one that goes slides out and collapses.
class YoursSection extends StatefulWidget {
  const YoursSection({
    super.key,
    required this.items,
    required this.onEdit,
    required this.onDelete,
    required this.onConfirmDelete,
    required this.onDeleteConfirmed,
    required this.onAdd,
  });

  final List<ReminderItem> items;
  final void Function(ReminderItem item) onEdit;

  /// The Delete button: confirms, then deletes.
  final void Function(ReminderItem item) onDelete;

  /// The swipe's confirm dialog. True when the person agreed.
  final Future<bool> Function(ReminderItem item) onConfirmDelete;

  /// The swipe finished after a yes: delete without asking again.
  final void Function(ReminderItem item) onDeleteConfirmed;
  final VoidCallback onAdd;

  @override
  State<YoursSection> createState() => _YoursSectionState();
}

class _YoursSectionState extends State<YoursSection> {
  /// Rows that already slid out by hand: their exit starts at the collapse.
  final Set<Object> _slidOut = <Object>{};

  /// The row that just arrived: it flashes lime.
  String? _flashId;

  @override
  void didUpdateWidget(YoursSection old) {
    super.didUpdateWidget(old);
    final before = {for (final i in old.items) i.id};
    final arrived = [
      for (final i in widget.items)
        if (!before.contains(i.id)) i.id,
    ];
    if (arrived.isEmpty) return;
    _slidOut.removeAll(arrived);
    _flashId = arrived.first;
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space3));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ReminderGroupHeader(
          title: RemindersCopy.yoursTitle,
          trailing: ReminderHeaderNote(RemindersCopy.yoursSubtitle),
        ),
        gap,
        if (widget.items.isNotEmpty) ...[
          ReminderGroupCard(
            rows: [
              AuroraAnimatedRows<ReminderItem>(
                items: widget.items,
                keyOf: (item) => item.id,
                flashKey: _flashId,
                slidOutKeys: _slidOut,
                divider: const Divider(
                  height: AuroraBorders.hairline,
                  thickness: AuroraBorders.hairline,
                  color: AuroraColors.inkBorder,
                ),
                builder: (context, item) => AuroraSwipeToDelete(
                  key: ValueKey(item.id),
                  confirm: () => widget.onConfirmDelete(item),
                  onDeleted: () {
                    setState(() => _slidOut.add(item.id));
                    widget.onDeleteConfirmed(item);
                  },
                  // No opaque fill here: the B4 lime is painted behind the
                  // row, and the swipe's red panel only fills the gap the
                  // row slides out of.
                  child: _ScrollIntoViewOnce(
                    active: item.id == _flashId,
                    child: ReminderOwnRow(
                      name: item.name,
                      meta: RemindersCopy.yoursMeta(
                        ReminderFrequency.label(
                          item.recurrence,
                          intervalYears: item.intervalYears,
                        ),
                        item.createdAt,
                      ),
                      onEdit: () => widget.onEdit(item),
                      onDelete: () => widget.onDelete(item),
                    ),
                  ),
                ),
              ),
            ],
          ),
          gap,
        ],
        ReminderAddRow(label: RemindersCopy.addReminder, onTap: widget.onAdd),
      ],
    );
  }
}

/// Scrolls its child into view once when it is mounted [active] (the reminder
/// that just arrived, B4), so a new row below the fold is seen.
class _ScrollIntoViewOnce extends StatefulWidget {
  const _ScrollIntoViewOnce({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<_ScrollIntoViewOnce> createState() => _ScrollIntoViewOnceState();
}

class _ScrollIntoViewOnceState extends State<_ScrollIntoViewOnce> {
  @override
  void initState() {
    super.initState();
    if (!widget.active) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        duration: AuroraMotion.of(context).jump(AuroraMotionRows.insert),
        curve: AuroraMotion.out,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
