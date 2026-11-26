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

  /// Writes the completion (and shows Undo). Called when the C1 pip leaves,
  /// 320 ms after the check; the row folds once it returns.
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
  /// Ids whose C1 check-off is playing or being written.
  final Set<String> _completing = {};

  /// Ids whose write is still in flight (the fold waits for it).
  final Set<String> _writing = {};

  /// The task being checked off. The write drops it from [OverdueCard.tasks]
  /// before the fold has played, so the card keeps drawing it until then.
  HomeTask? _ghost;

  /// Ids whose write waits for the fold: with two overdue tasks the write
  /// leaves one, which swaps this card for "Do this next" and would skip the
  /// fold. The write runs once the row has folded.
  final Set<String> _afterFold = {};

  void _start(HomeTask task) {
    if (_completing.contains(task.id)) return;
    setState(() {
      if (widget.tasks.length == 2) _afterFold.add(task.id);
      _completing.add(task.id);
      _ghost = task;
    });
  }

  /// The pip has left: write now. The score rolls when the server's number
  /// arrives; if the write fails the task is back in the list and the row
  /// returns (S1).
  Future<void> _write(HomeTask task) async {
    setState(() => _writing.add(task.id));
    try {
      await widget.onMarkDone(task);
      // The list the screen watches updates a frame after the write.
      await WidgetsBinding.instance.endOfFrame;
    } finally {
      if (mounted) {
        final stillOpen = widget.tasks.any((t) => t.id == task.id);
        setState(() {
          _writing.remove(task.id);
          if (stillOpen) _clear(task.id);
        });
      }
    }
  }

  /// The fold has played for a task whose write waited for it.
  Future<void> _writeAfterFold(HomeTask task) async {
    await _write(task);
    if (mounted) setState(() => _clear(task.id));
  }

  void _clear(String id) {
    _afterFold.remove(id);
    _completing.remove(id);
    if (_ghost?.id == id) _ghost = null;
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final tasks = widget.tasks;
    final ghost = _ghost;
    final showGhost = ghost != null && !tasks.any((t) => t.id == ghost.id);
    if (tasks.isEmpty && !showGhost) return const SizedBox.shrink();
    final lead = showGhost ? ghost : tasks.first;
    final rest = showGhost ? tasks : tasks.skip(1).toList();
    final rows = rest.take(OverdueCard.maxRows).toList();
    final more = rest.length - rows.length;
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
                  flyPip: true,
                  holdFold: _writing.contains(lead.id),
                  onLaunch: _afterFold.contains(lead.id)
                      ? null
                      : () => _write(lead),
                  onCompleted: () => _afterFold.contains(lead.id)
                      ? _writeAfterFold(lead)
                      : setState(() => _clear(lead.id)),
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
