import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../models/project_phase.dart';
import '../../phases_rules.dart';
import '../phase_card.dart';
import 'phase_exit_row.dart';
import 'phases_reorder_list.dart';

/// The rounded group of phase rows: expandable cards normally; in reorder
/// mode the separate numbered drag rows ([PhasesReorderList]).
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
    this.exitingIds = const {},
    required this.onExited,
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

  /// Phases whose delete was confirmed: their row plays the exit.
  final Set<String> exitingIds;

  /// A confirmed phase finished leaving; delete it for real.
  final ValueChanged<ProjectPhase> onExited;

  /// Other phase still active when the open one was set Active.
  final String? conflictName;
  final VoidCallback? onConflictMarkDone;
  final VoidCallback? onConflictKeepBoth;

  @override
  Widget build(BuildContext context) {
    if (reordering) {
      return PhasesReorderList(
        phases: phases,
        listKey: listKey,
        onEdit: onEdit,
        onDelete: onDelete,
        onReorder: onReorder,
        exitingIds: exitingIds,
        onExited: onExited,
      );
    }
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
        child: ColoredBox(color: AuroraColors.paper, child: _cardList()),
      ),
    );
  }

  Widget _cardList() {
    return Column(
      children: [
        for (var i = 0; i < phases.length; i++)
          PhaseExitRow(
            key: ValueKey('exit-${phases[i].id}'),
            exiting: exitingIds.contains(phases[i].id),
            onExited: () => onExited(phases[i]),
            child: Column(
              children: [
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
            ),
          ),
      ],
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
