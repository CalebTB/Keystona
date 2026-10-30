import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_c.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../home_problem_copy.dart';
import '../../models/home_task.dart';
import 'chevron_pill.dart';
import 'completion_collapse.dart';
import 'overdue_lead.dart';
import 'overdue_row.dart';

/// The "N OVERDUE" block: a coral-outline card with the most overdue task
/// large (Mark done / Snooze), up to [maxRows] compact rows, "+ N MORE
/// OVERDUE", an optional [extra] (quick wins) and the "Review all" button.
/// Two or more overdue tasks only; one is Do this next.
class OverdueCard extends StatefulWidget {
  const OverdueCard({
    super.key,
    required this.tasks,
    required this.today,
    required this.onMarkDone,
    required this.onSnooze,
    required this.onOpen,
    required this.onMenu,
    required this.onReviewAll,
    this.reviewTone = ChevronPillTone.outline,
    this.extra,
  });

  /// Rows shown under the top item.
  static const int maxRows = 2;

  /// Open overdue tasks, most overdue first.
  final List<HomeTask> tasks;
  final DateTime today;

  /// Writes the completion (and shows Undo). Called after the check, dim
  /// and collapse stages have played.
  final Future<void> Function(HomeTask task) onMarkDone;
  final ValueChanged<HomeTask> onSnooze;
  final ValueChanged<HomeTask> onOpen;
  final ValueChanged<HomeTask> onMenu;
  final VoidCallback onReviewAll;
  final ChevronPillTone reviewTone;

  /// Shown above the review button (the quick wins card).
  final Widget? extra;

  @override
  State<OverdueCard> createState() => _OverdueCardState();
}

class _OverdueCardState extends State<OverdueCard> {
  /// Ids whose completion is playing or being written.
  final Set<String> _completing = {};

  void _start(HomeTask task) {
    if (_completing.contains(task.id)) return;
    setState(() => _completing.add(task.id));
  }

  Future<void> _finish(HomeTask task) async {
    try {
      await widget.onMarkDone(task);
    } finally {
      if (mounted) setState(() => _completing.remove(task.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final tasks = widget.tasks;
    if (tasks.isEmpty) return const SizedBox.shrink();
    final lead = tasks.first;
    final rows = tasks.skip(1).take(OverdueCard.maxRows).toList();
    final more = tasks.length - 1 - rows.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel(label: HomeProblemCopy.overdueLabel(tasks.length)),
        SizedBox(height: a.of(AuroraHomeTabCSizes.labelBelow)),
        DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.banner,
            border: Border.all(
              color: AuroraColors.coral,
              width: AuroraBorders.emphasis,
            ),
          ),
          child: Padding(
            padding: a.all(AuroraSpacing.space7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CompletionCollapse(
                  key: ValueKey(lead.id),
                  completing: _completing.contains(lead.id),
                  onCompleted: () => _finish(lead),
                  builder: (context, progress) => OverdueLead(
                    task: lead,
                    today: widget.today,
                    progress: progress,
                    onMarkDone: () => _start(lead),
                    onSnooze: () => widget.onSnooze(lead),
                    onOpen: () => widget.onOpen(lead),
                    onMenu: () => widget.onMenu(lead),
                  ),
                ),
                SizedBox(height: a.of(AuroraSpacing.space5)),
                for (final t in rows)
                  OverdueRow(
                    key: ValueKey(t.id),
                    task: t,
                    today: widget.today,
                    onTap: () => widget.onOpen(t),
                    onLongPress: () => widget.onMenu(t),
                  ),
                if (more > 0)
                  Padding(
                    padding: EdgeInsets.only(
                      top: a.of(AuroraHomeTabCSizes.moreTop),
                      bottom: a.of(AuroraHomeTabCSizes.moreBottom),
                    ),
                    child: Text(
                      HomeProblemCopy.moreOverdue(more),
                      style: AuroraHomeTabCType.more,
                    ),
                  ),
                if (widget.extra != null) ...[
                  SizedBox(height: a.of(AuroraSpacing.space5)),
                  widget.extra!,
                ],
                SizedBox(height: a.of(AuroraSpacing.space5)),
                ChevronPill(
                  label: HomeProblemCopy.reviewAll(tasks.length),
                  tone: widget.reviewTone,
                  onTap: widget.onReviewAll,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      children: [
        Container(
          width: a.of(AuroraHomeTabCSizes.labelDot),
          height: a.of(AuroraHomeTabCSizes.labelDot),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AuroraColors.coral,
          ),
        ),
        SizedBox(width: a.of(AuroraHomeTabCSizes.labelDotGap)),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AuroraHomeTabCType.sectionLabel,
          ),
        ),
      ],
    );
  }
}
