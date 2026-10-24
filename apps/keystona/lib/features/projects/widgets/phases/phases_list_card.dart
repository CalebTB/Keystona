import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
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
    this.conflictName,
    this.onConflictMarkDone,
    this.onConflictKeepBoth,
  });

  final List<ProjectPhase> phases;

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
        border: Border.all(color: AuroraColors.inkBorder, width: AuroraBorders.regular),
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
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: phases.length,
      proxyDecorator: (child, _, _) => Material(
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
          child: child,
        ),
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
