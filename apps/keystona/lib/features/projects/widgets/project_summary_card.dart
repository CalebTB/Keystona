import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../presenters/project_detail_view.dart';
import '../presenters/project_tone.dart';
import 'project_budget_bar.dart';
import 'project_phase_bar.dart';
import 'project_pill.dart';

/// "Where it stands and what it has cost": the phase bar and the budget bar.
class ProjectSummaryCard extends StatelessWidget {
  const ProjectSummaryCard({super.key, required this.view});

  final ProjectDetailView view;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final phases = view.phases;
    return Container(
      padding: a.all(AuroraSpacing.space7),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (phases != null && view.phaseLine != null) _PhaseBlock(view: view),
          if (phases != null && view.budget != null) ...[
            SizedBox(height: a.of(AuroraSpacing.space6)),
            const Divider(
              height: AuroraBorders.hairline,
              thickness: AuroraBorders.hairline,
              color: AuroraColors.inkBorder,
            ),
            SizedBox(height: a.of(AuroraSpacing.space6)),
          ],
          if (view.budget != null) _BudgetBlock(view: view),
        ],
      ),
    );
  }
}

class _PhaseBlock extends StatelessWidget {
  const _PhaseBlock({required this.view});
  final ProjectDetailView view;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final bar = view.phases!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                view.phaseLine!,
                style: AuroraType.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            if (view.endsLabel != null) ...[
              SizedBox(width: a.of(AuroraSpacing.space3)),
              Flexible(child: Text(view.endsLabel!, style: AuroraType.meta)),
            ],
          ],
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        ProjectPhaseBar(
          segments: bar.segments,
          currentColor: ProjectTone.fill(bar.tone),
          height: AuroraProjectSizes.barHeightLg,
          gap: AuroraProjectSizes.barGapLg,
        ),
      ],
    );
  }
}

class _BudgetBlock extends StatelessWidget {
  const _BudgetBlock({required this.view});
  final ProjectDetailView view;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final budget = view.budget!;
    final chip = view.chip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: view.totalText,
                  style: AuroraType.number,
                  children: [
                    if (view.ofText != null)
                      TextSpan(
                        text: ' ${view.ofText}',
                        style: AuroraType.number.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AuroraColors.inkSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (chip != null) ...[
              SizedBox(width: a.of(AuroraSpacing.space3)),
              Flexible(child: ProjectPill(chip.label, tone: chip.tone)),
            ],
          ],
        ),
        if (budget.fraction != null) ...[
          SizedBox(height: a.of(AuroraSpacing.space3)),
          ProjectBudgetBar(
            fraction: budget.fraction!,
            color: ProjectTone.fill(budget.tone),
            height: AuroraProjectSizes.barHeightLg,
          ),
        ],
        if (view.leftLine != null) ...[
          SizedBox(height: a.of(AuroraSpacing.space3)),
          Text(view.leftLine!, style: AuroraType.meta),
        ],
      ],
    );
  }
}
