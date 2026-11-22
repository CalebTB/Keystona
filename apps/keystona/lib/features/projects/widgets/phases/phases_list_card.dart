import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../../core/motion/haptics.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_projects_phases.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../models/project_phase.dart';
import '../../phases_rules.dart';
import '../phase_card.dart';
import 'phase_reorder_row.dart';

/// The rounded group of phase rows: expandable cards normally, drag rows in
/// reorder mode.
class PhasesListCard extends StatelessWidget {
  const PhasesListCard({
    super.key,
    required this.phases,
    required this.numbers,
    required this.money,
    required this.reordering,
    required this.openId,
    required this.onToggle,
    required this.onStatus,
    required this.onEdit,
    required this.onDelete,
    required this.onReorder,
    this.listKey,
    this.conflictName,
    this.onConflictMarkDone,
    this.onConflictKeepBoth,
  });

  final List<ProjectPhase> phases;

  /// Key of the reorder list, so the lifted row can tell which slot it is over.
  final GlobalKey? listKey;

  /// "01" per phase id; null for a skipped phase.
  final Map<String, String?> numbers;
  final Map<String, PhaseMoney?> money;
  final bool reordering;

  /// The phase whose details are open.
  final String? openId;
  final ValueChanged<String> onToggle;
  final void Function(ProjectPhase phase, String status) onStatus;
  final ValueChanged<ProjectPhase> onEdit;
  final ValueChanged<ProjectPhase> onDelete;

  /// Moves the phase at `from` to index `to` (already adjusted for removal).
  final void Function(int from, int to) onReorder;

  /// Other phase still active when the open one was set Active.
  final String? conflictName;
  final VoidCallback? onConflictMarkDone;
  final VoidCallback? onConflictKeepBoth;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: ClipRRect(
        borderRadius: AuroraRadius.xl,
        child: ColoredBox(
          color: AuroraColors.paper,
          child: reordering ? _reorderList() : _cardList(),
        ),
      ),
    );
  }

  Widget _cardList() {
    return Column(
      children: [
        for (var i = 0; i < phases.length; i++) ...[
          if (i > 0) const _Hairline(),
          PhaseCard(
            key: ValueKey(phases[i].id),
            phase: phases[i],
            numberLabel: numbers[phases[i].id],
            money: money[phases[i].id],
            open: openId == phases[i].id,
            onToggle: () => onToggle(phases[i].id),
            onStatus: (s) => onStatus(phases[i], s),
            onEdit: () => onEdit(phases[i]),
            onDelete: () => onDelete(phases[i]),
            conflictName: openId == phases[i].id ? conflictName : null,
            onConflictMarkDone: onConflictMarkDone,
            onConflictKeepBoth: onConflictKeepBoth,
          ),
        ],
      ],
    );
  }

  Widget _reorderList() {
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
      itemBuilder: (context, i) => Column(
        key: ValueKey(phases[i].id),
        mainAxisSize: MainAxisSize.min,
        children: [
          if (i > 0) const _Hairline(),
          PhaseReorderRow(
            phase: phases[i],
            index: i,
            total: phases.length,
            onMove: (delta) => onReorder(i, i + delta),
          ),
        ],
      ),
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) => const Divider(
    height: AuroraBorders.hairline,
    thickness: AuroraBorders.hairline,
    color: AuroraColors.inkBorder,
  );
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
            borderRadius: AuroraRadius.lg,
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
