import '../../../../core/widgets/aurora/aurora_reveal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../models/project.dart';
import '../../models/project_phase.dart';
import '../../phases_copy.dart';
import '../../phases_paths.dart';
import '../../phases_rules.dart';
import '../../providers/phase_context_provider.dart';
import '../../providers/project_phases_provider.dart';
import '../../services/project_plan_service.dart';
import '../phase_list_skeleton.dart';
import '../phases/phases_panel_row.dart';

/// Phases section of ProjectDetail: the list of phases (done, now, ahead) and
/// "Manage phases", which opens PhasesEditor.
class PhasesPanel extends ConsumerWidget {
  const PhasesPanel({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final phasesAsync = ref.watch(projectPhasesProvider(project.id));
    final figures =
        ref.watch(phaseBudgetProvider(project.id)).value ?? PhaseBudgetFigures.empty;

    Widget list;
    if (phasesAsync.hasValue) {
      final phases = phasesAsync.value!;
      list = phases.isEmpty
          ? const _PanelNote(text: PhasesCopy.panelEmpty)
          : _PhaseGroup(phases: phases, figures: figures);
    } else if (phasesAsync.hasError) {
      list = _PanelError(
        onRetry: () => ref.invalidate(projectPhasesProvider(project.id)),
      );
    } else {
      list = const SizedBox.shrink();
    }
    list = AuroraSkeletonSwitcher(
      loading: !phasesAsync.hasValue && !phasesAsync.hasError,
      skeleton: const PhaseListSkeleton(showSummary: false),
      child: list,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        list,
        SizedBox(height: a.of(AuroraSpacing.space5)),
        SecondaryButton(
          label: PhasesCopy.manage,
          expand: true,
          onPressed: () => context.push<void>(PhasesPaths.list(project.id)),
        ),
      ],
    );
  }
}

class _PhaseGroup extends StatelessWidget {
  const _PhaseGroup({required this.phases, required this.figures});

  final List<ProjectPhase> phases;
  final PhaseBudgetFigures figures;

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
        child: Column(
          children: [
            for (var i = 0; i < phases.length; i++) ...[
              if (i > 0)
                const Divider(
                  height: AuroraBorders.hairline,
                  thickness: AuroraBorders.hairline,
                  color: AuroraColors.inkBorder,
                ),
              PhasesPanelRow(
                status: phases[i].status,
                name: phases[i].name,
                meta: _meta(phases[i], figures.spentFor(phases[i].id)),
                tag: _tag(phases[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _dates(ProjectPhase p) {
    final start = p.plannedStartDate;
    final end = p.plannedEndDate;
    if (start == null && end == null) return PhasesCopy.notScheduled;
    if (start == null || end == null) {
      return ProjectPlanService.shortDate(start ?? end!).toUpperCase();
    }
    return ProjectPlanService.rangeLabel(start, end).toUpperCase();
  }

  static String _meta(ProjectPhase p, double spent) {
    final dates = _dates(p);
    if (spent <= 0) return dates;
    final money = PhasesRules.money(spent);
    return switch (p.status) {
      'completed' => '$dates · $money',
      'in_progress' || 'on_hold' => '$dates · ${PhasesCopy.soFar(money).toUpperCase()}',
      _ => dates,
    };
  }

  static String _tag(ProjectPhase p) => switch (p.status) {
        'completed' => PhasesCopy.tagDone,
        'in_progress' || 'on_hold' => PhasesCopy.tagNow,
        'cancelled' => PhasesCopy.tagSkip,
        _ => p.plannedStartDate == null
            ? ''
            : ProjectPlanService.shortDate(p.plannedStartDate!).toUpperCase(),
      };
}

class _PanelNote extends StatelessWidget {
  const _PanelNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: a.of(AuroraSpacing.space5)),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AuroraType.body.copyWith(color: AuroraColors.inkBody),
      ),
    );
  }
}

class _PanelError extends StatelessWidget {
  const _PanelError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _PanelNote(text: PhasesCopy.loadError),
        GhostButton(label: PhasesCopy.retry, onPressed: onRetry),
      ],
    );
  }
}
