import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_motion.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../services/providers/service_providers.dart';
import '../../../core/theme/aurora_projects_phases.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../models/project.dart';
import '../models/project_phase.dart';
import '../phases_copy.dart';
import '../phases_delete_flow.dart';
import '../phases_online_guard.dart';
import '../phases_paths.dart';
import '../phases_rules.dart';
import '../providers/phase_context_provider.dart';
import '../providers/project_phases_provider.dart';
import '../services/project_status_service.dart';
import '../widgets/phase_list_skeleton.dart';
import '../widgets/phases/phase_segments_bar.dart';
import '../widgets/phases/phases_add_section.dart';
import '../widgets/phases/phases_clash_note.dart';
import '../widgets/phases/phases_header.dart';
import '../widgets/phases/phases_list_card.dart';
import '../widgets/phases/phases_summary_card.dart';
import '../widgets/phases/phases_top_bar.dart';

/// PhasesEditor (kit 5.5): the plan of a project at a glance, with status,
/// order, dates and money per phase.
///
/// Route: `/projects/:projectId/phases`. [onAllDone] runs when the last
/// non-skipped phase is set Done (or Skipped) and nothing is left to do; the
/// ProjectDetail owner uses it to offer "Mark project finished". This screen
/// never writes the project status itself.
class PhasesScreen extends ConsumerStatefulWidget {
  const PhasesScreen({super.key, required this.projectId, this.onAllDone});

  final String projectId;
  final VoidCallback? onAllDone;

  /// Suggestions offered under the add field.
  static const int suggestionLimit = 3;

  /// Suggestions offered while the project has no phases yet.
  static const int emptySuggestionLimit = 6;

  @override
  ConsumerState<PhasesScreen> createState() => _PhasesScreenState();
}

class _PhasesScreenState extends ConsumerState<PhasesScreen> {
  bool _reordering = false;
  bool _orderSaved = false;
  Timer? _savedTimer;
  final GlobalKey _reorderKey = GlobalKey();

  @override
  void dispose() {
    _savedTimer?.cancel();
    super.dispose();
  }

  String? _openId;

  /// Set when a phase was made Active while another one still was: the open
  /// row asks whether to mark [_conflictOtherId] done.
  String? _conflictOtherId;

  ProjectPhasesNotifier get _notifier =>
      ref.read(projectPhasesProvider(widget.projectId).notifier);

  List<ProjectPhase> get _phases =>
      ref.read(projectPhasesProvider(widget.projectId)).value ?? const [];

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(PhasesPaths.detail(widget.projectId));
    }
  }

  void _toggleOpen(String id) => setState(() {
    _openId = _openId == id ? null : id;
    _conflictOtherId = null;
  });

  void _toggleReorder() => setState(() {
    _reordering = !_reordering;
    _orderSaved = false;
    _openId = null;
    _conflictOtherId = null;
  });

  void _failed(String message) {
    if (mounted) SnackbarService.showError(context, message);
  }

  Future<void> _refresh() async {
    ref.invalidate(phaseBudgetProvider(widget.projectId));
    await _notifier.refresh();
  }

  Future<void> _add(String name) async {
    if (!PhasesOnlineGuard.ensure(context, ref)) return;
    final notifier = _notifier;
    try {
      final phase = await notifier.add(name);
      if (mounted) setState(() => _openId = phase.id);
    } catch (_) {
      _failed(PhasesCopy.couldNotAdd);
    }
  }

  Future<void> _setStatus(ProjectPhase phase, String status) async {
    if (phase.status == status) return;
    if (!PhasesOnlineGuard.ensure(context, ref)) return;
    final notifier = _notifier;
    final before = _phases;
    final wasAllDone = PhasesRules.allCountedDone(before);
    final other = status == 'in_progress'
        ? PhasesRules.otherActive(before, phase.id)
        : null;
    setState(() => _conflictOtherId = other?.id);
    try {
      await notifier.setStatus(phase.id, status);
    } catch (_) {
      _failed(PhasesCopy.couldNotSave);
      return;
    }
    if (!mounted || wasAllDone) return;
    if (PhasesRules.allCountedDone(_phases)) widget.onAllDone?.call();
  }

  Future<void> _markOtherDone() async {
    final id = _conflictOtherId;
    if (id == null) return;
    setState(() => _conflictOtherId = null);
    if (!PhasesOnlineGuard.ensure(context, ref)) return;
    try {
      await _notifier.setStatus(id, 'completed');
    } catch (_) {
      _failed(PhasesCopy.couldNotSave);
    }
  }

  Future<void> _reorder(int from, int to) async {
    final phases = _phases;
    if (to < 0 || to >= phases.length || from == to) return;
    if (!PhasesOnlineGuard.ensure(context, ref)) return;
    final ids = [for (final p in phases) p.id];
    ids.insert(to, ids.removeAt(from));
    try {
      await _notifier.reorder(ids);
      if (!mounted) return;
      setState(() => _orderSaved = true);
      _savedTimer?.cancel();
      _savedTimer = Timer(AuroraMotionProjects.orderSavedHold, () {
        if (mounted) setState(() => _orderSaved = false);
      });
    } catch (_) {
      _failed(PhasesCopy.couldNotReorder);
    }
  }

  Future<void> _delete(ProjectPhase phase) async {
    final deleted = await PhasesDeleteFlow.delete(context, ref, phase);
    if (deleted && mounted) setState(() => _openId = null);
  }

  void _edit(ProjectPhase phase) => context.push<void>(
    PhasesPaths.edit(widget.projectId, phase.id),
    extra: phase,
  );

  @override
  Widget build(BuildContext context) {
    // Keeps the connectivity stream alive so PhasesOnlineGuard can read it.
    ref.watch(isOnlineProvider);
    final phasesAsync = ref.watch(projectPhasesProvider(widget.projectId));
    final project = ref.watch(phaseProjectProvider(widget.projectId)).value;
    final topBar = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.aurora.of(AuroraSpacing.screenPadH),
      ),
      child: PhasesTopBar(
        backLabel: project?.name ?? PhasesCopy.back,
        onBack: _back,
        reordering: _reordering,
        onToggleReorder: _toggleReorder,
        canReorder: (phasesAsync.value?.length ?? 0) > 1,
      ),
    );

    final Widget body;
    if (phasesAsync.hasValue) {
      body = _Content(
        project: project,
        phases: phasesAsync.value!,
        topBar: topBar,
        reordering: _reordering,
        orderSaved: _orderSaved,
        reorderKey: _reorderKey,
        openId: _openId,
        conflictOtherId: _conflictOtherId,
        projectId: widget.projectId,
        onRefresh: _refresh,
        onToggle: _toggleOpen,
        onStatus: _setStatus,
        onEdit: _edit,
        onDelete: _delete,
        onReorder: _reorder,
        onAdd: _add,
        onConflictMarkDone: _markOtherDone,
        onConflictKeepBoth: () => setState(() => _conflictOtherId = null),
      );
    } else if (phasesAsync.hasError) {
      body = Column(
        children: [
          topBar,
          Expanded(
            child: ErrorView(
              message: PhasesCopy.loadError,
              onRetry: () =>
                  ref.invalidate(projectPhasesProvider(widget.projectId)),
            ),
          ),
        ],
      );
    } else {
      body = _Frame(
        topBar: topBar,
        projectName: project?.name,
        child: const PhaseListSkeleton(),
      );
    }

    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

/// Scrolling page frame: top bar, header, then [child], centered and capped on
/// wide screens.
class _Frame extends StatelessWidget {
  const _Frame({
    required this.topBar,
    required this.projectName,
    required this.child,
    this.onRefresh,
  });

  final Widget topBar;
  final String? projectName;
  final Widget child;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final scroll = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  topBar,
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      a.of(AuroraSpacing.screenPadH),
                      0,
                      a.of(AuroraSpacing.screenPadH),
                      a.of(AuroraSpacing.screenPadBottom),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PhasesHeader(projectName: projectName),
                        SizedBox(height: a.of(AuroraSpacing.space8)),
                        child,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
    return onRefresh == null
        ? scroll
        : RefreshIndicator(onRefresh: onRefresh!, child: scroll);
  }
}

/// The loaded page: overview, list, notes and the add section.
class _Content extends ConsumerWidget {
  const _Content({
    required this.project,
    required this.phases,
    required this.topBar,
    required this.reordering,
    required this.orderSaved,
    required this.reorderKey,
    required this.openId,
    required this.conflictOtherId,
    required this.projectId,
    required this.onRefresh,
    required this.onToggle,
    required this.onStatus,
    required this.onEdit,
    required this.onDelete,
    required this.onReorder,
    required this.onAdd,
    required this.onConflictMarkDone,
    required this.onConflictKeepBoth,
  });

  final Project? project;
  final List<ProjectPhase> phases;
  final Widget topBar;
  final bool reordering;
  final bool orderSaved;
  final GlobalKey reorderKey;
  final String? openId;
  final String? conflictOtherId;
  final String projectId;
  final Future<void> Function() onRefresh;
  final ValueChanged<String> onToggle;
  final void Function(ProjectPhase, String) onStatus;
  final ValueChanged<ProjectPhase> onEdit;
  final ValueChanged<ProjectPhase> onDelete;
  final void Function(int, int) onReorder;
  final ValueChanged<String> onAdd;
  final VoidCallback onConflictMarkDone;
  final VoidCallback onConflictKeepBoth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final figures =
        ref.watch(phaseBudgetProvider(projectId)).value ??
        PhaseBudgetFigures.empty;
    final templates = project == null
        ? const <PhaseTemplate>[]
        : ref.watch(phaseTemplatesProvider(project!.projectType)).value ??
              const <PhaseTemplate>[];
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    final counted = ProjectStatusService.counted(phases);
    final taken = {for (final p in phases) p.name.toLowerCase()};
    final limit = phases.isEmpty
        ? PhasesScreen.emptySuggestionLimit
        : PhasesScreen.suggestionLimit;
    final suggestions = [
      for (final t in templates)
        if (!taken.contains(t.name.toLowerCase())) t.name,
    ].take(limit).toList();
    final typeLabel = ProjectTypes.all
        .where((t) => t.value == project?.projectType && t.value != 'other')
        .map((t) => t.label)
        .firstOrNull;
    final clash = PhasesRules.clashNote(phases);
    final conflictName = phases
        .where((p) => p.id == conflictOtherId)
        .map((p) => p.name)
        .firstOrNull;
    final budget = project?.estimatedBudget ?? figures.total;
    final planned = PhasesRules.plannedTotal(phases);

    return _Frame(
      topBar: topBar,
      projectName: project?.name,
      onRefresh: onRefresh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (phases.isNotEmpty) ...[
            PhasesSummaryCard(
              title: PhasesRules.summaryTitle(phases),
              range: PhasesRules.summaryRange(phases),
              segments: [
                for (final p in counted)
                  PhaseSegment(
                    p.status,
                    fraction: (p.plannedBudget ?? 0) > 0
                        ? figures.spentFor(p.id) / p.plannedBudget!
                        : 0,
                  ),
              ],
              planText: budget > 0
                  ? PhasesCopy.givenToPhases(
                      PhasesRules.money(planned),
                      PhasesRules.money(budget),
                    )
                  : PhasesCopy.planNoBudget,
              chip: budget > 0 ? PhasesRules.planChip(planned, budget) : null,
            ),
            gap,
            if (reordering) ...[
              const _ReorderHint(),
              SizedBox(height: a.of(AuroraSpacing.space5)),
            ],
            PhasesListCard(
              phases: phases,
              numbers: PhasesRules.numbers(phases),
              money: {
                for (final p in phases)
                  p.id: PhasesRules.phaseMoney(p, figures.spentFor(p.id)),
              },
              reordering: reordering,
              listKey: reorderKey,
              openId: openId,
              onToggle: onToggle,
              onStatus: onStatus,
              onEdit: onEdit,
              onDelete: onDelete,
              onReorder: onReorder,
              conflictName: conflictName,
              onConflictMarkDone: onConflictMarkDone,
              onConflictKeepBoth: onConflictKeepBoth,
            ),
            if (reordering) _OrderSavedChip(visible: orderSaved),
            if (clash != null) ...[gap, PhasesClashNote(text: clash)],
          ] else ...[
            Text(PhasesCopy.emptyTitle, style: AuroraType.h2),
            SizedBox(height: a.of(AuroraSpacing.space2)),
            Text(
              PhasesCopy.emptyBody,
              style: AuroraType.body.copyWith(color: AuroraColors.inkBody),
            ),
          ],
          if (!reordering) ...[
            gap,
            PhasesAddSection(
              suggestions: suggestions,
              suggestionsLabel: typeLabel == null
                  ? PhasesCopy.suggestionsGeneric
                  : PhasesCopy.suggestionsFor(typeLabel),
              onAdd: onAdd,
            ),
          ],
        ],
      ),
    );
  }
}

class _ReorderHint extends StatelessWidget {
  const _ReorderHint();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.drag_indicator_rounded,
          size: a.of(AuroraPhaseSizes.noteIcon),
          color: AuroraColors.cobalt,
        ),
        SizedBox(width: a.of(AuroraSpacing.space3)),
        Expanded(
          child: Text(
            PhasesCopy.reorderHint,
            style: AuroraType.body.copyWith(color: AuroraColors.inkBody),
          ),
        ),
      ],
    );
  }
}

/// D7 (MxReorder `G12`): the lime "Order saved · dates shifted" chip under the
/// list after a reorder saves.
class _OrderSavedChip extends StatelessWidget {
  const _OrderSavedChip({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final motion = AuroraMotion.of(context);
    return AnimatedSize(
      duration: motion.jump(AuroraMotion.row),
      curve: AuroraMotion.out,
      alignment: Alignment.topLeft,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: motion.duration(AuroraMotion.row),
        curve: AuroraMotion.out,
        child: visible
            ? Padding(
                padding: EdgeInsets.only(top: a.of(AuroraSpacing.space5)),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Semantics(
                    liveRegion: true,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AuroraColors.lime,
                        borderRadius: AuroraRadius.full,
                      ),
                      child: Padding(
                        padding: a.symmetric(
                          horizontal: AuroraSpacing.space4,
                          vertical: AuroraSpacing.space2,
                        ),
                        child: Text(
                          PhasesCopy.orderSaved,
                          style: AuroraType.chip.copyWith(
                            color: AuroraColors.oliveDeep,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : const SizedBox(width: double.infinity),
      ),
    );
  }
}
