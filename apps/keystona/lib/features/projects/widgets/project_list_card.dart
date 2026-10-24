import 'package:flutter/cupertino.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../presenters/project_card_view.dart';
import '../presenters/project_tone.dart';
import 'project_blueprint_tile.dart';
import 'project_budget_bar.dart';
import 'project_phase_bar.dart';
import 'project_pill.dart';
import '../services/project_status_service.dart';

/// One in-progress project: cover, name, phase bar with schedule words and a
/// budget bar with what is left. Tapping opens the project.
class ProjectListCard extends StatelessWidget {
  const ProjectListCard({super.key, required this.view, required this.onTap});

  final ProjectCardView view;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: view.name,
      child: Padding(
        padding: a.all(AuroraSpacing.space6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox.square(
              dimension: a.of(AuroraProjectSizes.coverThumb),
              child: ProjectBlueprintTile(
                cell: a.of(AuroraProjectSizes.thumbGridCell),
                radius: AuroraRadius.md,
                imageUrl: view.coverUrl,
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TitleRow(view: view),
                  if (!view.phases.isEmpty) ...[
                    SizedBox(height: a.of(AuroraProjectSizes.cardRowGap)),
                    _PhaseRow(phases: view.phases),
                  ],
                  SizedBox(height: a.of(AuroraProjectSizes.cardRowGap)),
                  _BudgetRow(budget: view.budget),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.view});
  final ProjectCardView view;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                view.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuroraProjectType.cardTitle,
              ),
              SizedBox(height: a.of(AuroraSpacing.space1)),
              Text(view.meta, style: AuroraType.meta),
            ],
          ),
        ),
        SizedBox(width: a.of(AuroraSpacing.space3)),
        Icon(
          CupertinoIcons.chevron_right,
          size: a.of(AuroraProjectSizes.chevron),
          color: AuroraColors.inkPlaceholder,
        ),
      ],
    );
  }
}

class _PhaseRow extends StatelessWidget {
  const _PhaseRow({required this.phases});
  final PhaseBarView phases;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final label = phases.number == null
        ? 'PHASES DONE'
        : 'PHASE ${phases.number}/${phases.total}';
    return _BarRow(
      label: label,
      bar: ProjectPhaseBar(
        segments: phases.segments,
        currentColor: ProjectTone.fill(phases.tone),
        height: AuroraProjectSizes.barHeight,
        gap: AuroraProjectSizes.barGap,
      ),
      trailing: Text(
        phases.statusText,
        textAlign: TextAlign.right,
        style: AuroraProjectType.barStatus.copyWith(
          color: ProjectTone.text(phases.tone),
        ),
      ),
      gap: a.of(AuroraSpacing.space4),
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({required this.budget});
  final BudgetLineView budget;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final fraction = budget.fraction;
    final trailing = budget.overChip != null
        ? ProjectPill(budget.overChip!, tone: StatusTone.coral)
        : Text(
            budget.text ?? '',
            textAlign: TextAlign.right,
            style: AuroraProjectType.barStatus.copyWith(
              color: budget.tone == StatusTone.cobalt ||
                      budget.tone == StatusTone.neutral
                  ? AuroraColors.inkSecondary
                  : ProjectTone.text(budget.tone),
            ),
          );
    return _BarRow(
      label: budget.spentText,
      bar: fraction == null
          ? const SizedBox.shrink()
          : ProjectBudgetBar(
              fraction: fraction,
              color: ProjectTone.fill(budget.tone),
              height: AuroraProjectSizes.barHeight,
            ),
      trailing: trailing,
      gap: a.of(AuroraSpacing.space4),
    );
  }
}

/// label | bar | trailing, with the label and trailing at a minimum width so
/// the bars of different rows line up. At large text sizes the bar drops
/// under the words instead of being squeezed.
class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.label,
    required this.bar,
    required this.trailing,
    required this.gap,
  });

  final String label;
  final Widget bar;
  final Widget trailing;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final labelText = Text(label, style: AuroraProjectType.barLabel);
    if (a.textScale > AuroraProjectSizes.stackTextScale) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: labelText),
              SizedBox(width: gap),
              Flexible(child: trailing),
            ],
          ),
          SizedBox(height: a.of(AuroraSpacing.space2)),
          bar,
        ],
      );
    }
    return Row(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: a.of(AuroraProjectSizes.barLabelMin),
          ),
          child: labelText,
        ),
        SizedBox(width: gap),
        Expanded(child: bar),
        SizedBox(width: gap),
        ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: a.of(AuroraProjectSizes.barStatusMin),
          ),
          child: Align(alignment: Alignment.centerRight, child: trailing),
        ),
      ],
    );
  }
}
