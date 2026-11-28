import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../../core/motion/haptics.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_projects_phases.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../models/project_phase.dart';
import 'phase_exit_row.dart';
import 'phase_reorder_row.dart';

/// Reorder mode (MxReorder): separate rounded rows, each with its number,
/// timeline, Edit / Delete and the drag handle. Hold a row or drag the handle.
class PhasesReorderList extends StatelessWidget {
  const PhasesReorderList({
    super.key,
    required this.phases,
    required this.onEdit,
    required this.onDelete,
    required this.onReorder,
    this.exitingIds = const {},
    required this.onExited,
    this.listKey,
  });

  final List<ProjectPhase> phases;

  /// Key of the list, so the lifted row can tell which slot it is over.
  final GlobalKey? listKey;
  final ValueChanged<ProjectPhase> onEdit;
  final ValueChanged<ProjectPhase> onDelete;

  /// Phases whose delete was confirmed: their row plays the exit.
  final Set<String> exitingIds;

  /// A confirmed phase finished leaving; delete it for real.
  final ValueChanged<ProjectPhase> onExited;

  /// Moves the phase at `from` to index `to` (already adjusted for removal).
  final void Function(int from, int to) onReorder;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ReorderableListView.builder(
      key: listKey,
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: phases.length,
      proxyDecorator: (child, _, animation) => _LiftedRow(
        animation: animation,
        listBox: listKey,
        rows: phases.length,
        child: child,
      ),
      onReorder: (oldIndex, newIndex) =>
          onReorder(oldIndex, newIndex > oldIndex ? newIndex - 1 : newIndex),
      itemBuilder: (context, i) => PhaseExitRow(
        key: ValueKey(phases[i].id),
        exiting: exitingIds.contains(phases[i].id),
        onExited: () => onExited(phases[i]),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: i < phases.length - 1 ? a.of(AuroraSpacing.space3) : 0,
          ),
          child: PhaseReorderRow(
            phase: phases[i],
            index: i,
            total: phases.length,
            onMove: (delta) => onReorder(i, i + delta),
            onEdit: () => onEdit(phases[i]),
            onDelete: () => onDelete(phases[i]),
          ),
        ),
      ),
    );
  }
}

/// D7: the held row lifts to 104% with the cobalt ring and shadow, and ticks
/// once for every slot it crosses (the other rows step aside as it goes).
class _LiftedRow extends StatefulWidget {
  const _LiftedRow({
    required this.animation,
    required this.listBox,
    required this.rows,
    required this.child,
  });

  final Animation<double> animation;
  final GlobalKey? listBox;
  final int rows;
  final Widget child;

  @override
  State<_LiftedRow> createState() => _LiftedRowState();
}

class _LiftedRowState extends State<_LiftedRow>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  int? _slot;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) => _check())..start();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  void _check() {
    final list = widget.listBox?.currentContext?.findRenderObject();
    final me = context.findRenderObject();
    if (list is! RenderBox ||
        me is! RenderBox ||
        !list.hasSize ||
        !me.hasSize) {
      return;
    }
    if (widget.rows < 1 || list.size.height <= 0) return;
    final rowHeight = list.size.height / widget.rows;
    final centre = me.localToGlobal(me.size.center(Offset.zero));
    final dy = list.globalToLocal(centre).dy;
    final slot = (dy / rowHeight).floor().clamp(0, widget.rows - 1);
    final last = _slot;
    _slot = slot;
    if (last != null && last != slot) AuroraHaptics.selection(context);
  }

  @override
  Widget build(BuildContext context) {
    final motion = AuroraMotion.of(context);
    return AnimatedBuilder(
      animation: widget.animation,
      builder: (context, child) {
        final t = motion.animates()
            ? AuroraMotion.overshoot.transform(widget.animation.value)
            : widget.animation.value;
        return Transform.scale(
          scale: 1 + (AuroraMotionProjects.reorderLiftScale - 1) * t,
          child: child,
        );
      },
      child: Material(
        type: MaterialType.transparency,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AuroraColors.paper,
            borderRadius: AuroraRadius.xl,
            boxShadow: AuroraPhaseShadows.lift,
            border: Border.all(
              color: AuroraPhaseShadows.liftRing,
              width: AuroraBorders.emphasis,
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
