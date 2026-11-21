import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../services/providers/service_providers.dart';
import '../../../core/theme/aurora_projects_phases.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_form_section.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../core/widgets/aurora/aurora_text_field.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../models/project_phase.dart';
import '../phase_form_controller.dart';
import '../phases_copy.dart';
import '../phases_delete_flow.dart';
import '../phases_online_guard.dart';
import '../phases_rules.dart';
import '../providers/phase_context_provider.dart';
import '../providers/project_phases_provider.dart';
import '../services/project_plan_service.dart';
import '../services/project_status_service.dart';
import '../widgets/invalid_save_target.dart';
import '../widgets/phases/phase_budget_block.dart';
import '../widgets/phases/phase_date_field.dart';
import '../widgets/phases/phase_form_header.dart';
import '../widgets/phases/phase_status_picker.dart';
import '../widgets/phases/phase_tone_colors.dart';
import '../../../core/widgets/aurora/aurora_button.dart';

/// PhaseEdit (kit 5.6): edit one phase, or add one with details
/// (`/projects/:projectId/phases/create`). Drawn as the kit's sheet header
/// (Cancel | title | Save phase).
///
/// Pass [existingPhase] (router `extra`) or [phaseId] (path parameter) to
/// edit. [onAllDone] runs when saving made every non-skipped phase Done.
class PhaseFormScreen extends ConsumerStatefulWidget {
  const PhaseFormScreen({
    super.key,
    required this.projectId,
    this.existingPhase,
    this.phaseId,
    this.onAllDone,
  });

  final String projectId;
  final ProjectPhase? existingPhase;
  final String? phaseId;
  final VoidCallback? onAllDone;

  /// Date pickers reach this many years back and ahead of the date shown.
  static const int datePickerYearsBack = 5;
  static const int datePickerYearsAhead = 10;

  @override
  ConsumerState<PhaseFormScreen> createState() => _PhaseFormScreenState();
}

class _PhaseFormScreenState extends ConsumerState<PhaseFormScreen> {
  late final PhaseFormController _form;
  SaveStatus _status = SaveStatus.idle;
  final _formKey = GlobalKey<FormState>();
  final _nameSlot = InvalidSaveSlot();
  final _endSlot = InvalidSaveSlot();
  bool _tried = false;

  @override
  void initState() {
    super.initState();
    _form = PhaseFormController(existing: _resolve());
  }

  ProjectPhase? _resolve() {
    final given = widget.existingPhase;
    if (given != null) return given;
    final id = widget.phaseId;
    if (id == null) return null;
    final phases = ref.read(projectPhasesProvider(widget.projectId)).value;
    return phases?.where((p) => p.id == id).firstOrNull;
  }

  @override
  void dispose() {
    _form.dispose();
    _nameSlot.dispose();
    _endSlot.dispose();
    super.dispose();
  }

  bool get _editing => widget.existingPhase != null || widget.phaseId != null;

  Future<void> _pickDate({required bool isStart}) async {
    final today = ProjectPlanService.dateOnly(DateTime.now());
    final current = isStart ? _form.start : _form.end;
    final anchor = current ?? (isStart ? null : _form.start) ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: anchor,
      firstDate: DateTime(anchor.year - PhaseFormScreen.datePickerYearsBack),
      lastDate: DateTime(anchor.year + PhaseFormScreen.datePickerYearsAhead),
    );
    if (picked == null) return;
    isStart ? _form.setStart(picked) : _form.setEnd(picked);
  }

  /// A6: Save was tapped with an invalid field. Show the error, then shake
  /// and scroll to the first invalid one. Nothing is saved.
  void _rejectSave() {
    setState(() => _tried = true);
    _formKey.currentState?.validate();
    (_form.name.text.trim().isEmpty ? _nameSlot : _endSlot).reveal(context);
  }

  Future<void> _save(ProjectPhase? existing) async {
    if (_status == SaveStatus.saving) return;
    if (!_form.canSave) return _rejectSave();
    if (!PhasesOnlineGuard.ensure(context, ref)) return;
    final notifier = ref.read(projectPhasesProvider(widget.projectId).notifier);
    final router = GoRouter.of(context);
    var allDone = false;
    try {
      await runSave(
        context,
        onStatus: (s) {
          if (mounted) setState(() => _status = s);
        },
        save: () async {
          final id =
              existing?.id ??
              (await notifier.add(
                _form.name.text,
                description: _form.description.text,
                plannedStartDate: _form.start,
                plannedEndDate: _form.end,
                plannedBudget: _form.budgetAmount,
              )).id;
          if (existing != null) {
            await notifier.saveDetails(
              id,
              name: _form.name.text,
              description: _form.description.text,
              plannedStartDate: _form.start,
              plannedEndDate: _form.end,
              plannedBudget: _form.budgetAmount,
            );
          }
          final wasAllDone = PhasesRules.allCountedDone(_phases());
          if (_form.status != _form.originalStatus) {
            await notifier.setStatus(id, _form.status);
          }
          allDone = !wasAllDone && PhasesRules.allCountedDone(_phases());
          return SaveOutcome.saved;
        },
        onDone: () {
          router.pop();
          if (allDone) widget.onAllDone?.call();
        },
      );
    } catch (_) {
      if (!mounted) return;
      SnackbarService.showError(context, PhasesCopy.couldNotSave);
    }
  }

  List<ProjectPhase> _phases() =>
      ref.read(projectPhasesProvider(widget.projectId)).value ?? const [];

  Future<void> _delete(ProjectPhase phase) async {
    final router = GoRouter.of(context);
    final deleted = await PhasesDeleteFlow.delete(context, ref, phase);
    if (deleted && mounted) router.pop();
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the connectivity stream alive so PhasesOnlineGuard can read it.
    ref.watch(isOnlineProvider);
    final phases =
        ref.watch(projectPhasesProvider(widget.projectId)).value ?? const [];
    final existing =
        widget.existingPhase ??
        phases.where((p) => p.id == widget.phaseId).firstOrNull;
    final figures =
        ref.watch(phaseBudgetProvider(widget.projectId)).value ??
        PhaseBudgetFigures.empty;
    final a = context.aurora;

    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _form,
          builder: (context, _) => Column(
            children: [
              PhaseFormHeader(
                title: _editing ? PhasesCopy.editTitle : PhasesCopy.newTitle,
                status: _status,
                onCancel: () => context.pop(),
                onSave: _status != SaveStatus.saving
                    ? () => _save(existing)
                    : null,
              ),
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          a.of(AuroraSpacing.screenPadH),
                          a.of(AuroraSpacing.space8),
                          a.of(AuroraSpacing.screenPadH),
                          a.of(AuroraSpacing.space10),
                        ),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: _tried
                              ? AutovalidateMode.onUserInteraction
                              : AutovalidateMode.disabled,
                          child: _FormBody(
                            nameSlot: _nameSlot,
                            endSlot: _endSlot,
                            form: _form,
                            phases: phases,
                            existing: existing,
                            spent: existing == null
                                ? 0
                                : figures.spentFor(existing.id),
                            onPickDate: _pickDate,
                            onDelete: existing == null
                                ? null
                                : () => _delete(existing),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormBody extends StatelessWidget {
  const _FormBody({
    required this.nameSlot,
    required this.endSlot,
    required this.form,
    required this.phases,
    required this.existing,
    required this.spent,
    required this.onPickDate,
    required this.onDelete,
  });

  final InvalidSaveSlot nameSlot;
  final InvalidSaveSlot endSlot;
  final PhaseFormController form;
  final List<ProjectPhase> phases;
  final ProjectPhase? existing;
  final double spent;
  final Future<void> Function({required bool isStart}) onPickDate;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final loc = MaterialLocalizations.of(context);
    String? fmt(DateTime? d) => d == null ? null : loc.formatShortDate(d);
    final stack =
        MediaQuery.textScalerOf(context).scale(1) >
        AuroraPhaseSizes.stackTextScale;
    final help = PhasesRules.scheduleHelp(
      phases: phases,
      phaseId: existing?.id,
      start: form.start,
      end: form.end,
    );
    final statusHelp = PhasesRules.statusHelp(
      selected: form.status,
      original: form.originalStatus,
      phases: phases,
      phaseId: existing?.id,
    );
    final startField = PhaseDateField(
      label: PhasesCopy.startsLabel,
      value: fmt(form.start),
      onTap: () => onPickDate(isStart: true),
    );
    final endField = InvalidSaveTarget(
      slot: endSlot,
      child: PhaseDateField(
        label: PhasesCopy.endsLabel,
        value: fmt(form.end),
        error: form.endsBeforeStart,
        onTap: () => onPickDate(isStart: false),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InvalidSaveTarget(
          slot: nameSlot,
          child: AuroraTextField(
            label: PhasesCopy.nameLabel,
            controller: form.name,
            required: true,
            hintText: PhasesCopy.namePlaceholder,
            maxLength: PhaseFormController.nameMax,
            validator: (t) =>
                (t ?? '').trim().isEmpty ? PhasesCopy.nameRequired : null,
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space7)),
        AuroraTextField(
          label: PhasesCopy.whatLabel,
          controller: form.description,
          hintText: PhasesCopy.whatPlaceholder,
          maxLength: PhaseFormController.descriptionMax,
          maxLines: AuroraPhaseSizes.descriptionLines,
        ),
        AuroraFormSection(
          title: PhasesCopy.scheduleSection,
          children: [
            if (stack) ...[
              startField,
              endField,
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: startField),
                  SizedBox(width: a.of(AuroraSpacing.space4)),
                  Expanded(child: endField),
                ],
              ),
            if (help != null)
              Text(
                help.text,
                style: AuroraType.helper.copyWith(
                  fontWeight: help.tone == PhaseTone.quiet
                      ? null
                      : FontWeight.w600,
                  color: help.tone == PhaseTone.quiet
                      ? AuroraColors.inkHelper
                      : help.tone.text,
                ),
              ),
          ],
        ),
        AuroraFormSection(
          title: PhasesCopy.budgetSection,
          children: [
            ListenableBuilder(
              listenable: form.budget,
              builder: (context, _) => PhaseBudgetBlock(
                controller: form.budget,
                spent: spent,
                plan: form.budgetAmount ?? 0,
                showUse: existing != null,
              ),
            ),
          ],
        ),
        AuroraFormSection(
          title: PhasesCopy.statusSection,
          children: [
            PhaseStatusPicker(
              selected: form.status,
              allowed: ProjectStatusService.allowedPhaseStatuses(
                form.originalStatus,
              ),
              onPick: form.setStatus,
            ),
            if (statusHelp != null) Text(statusHelp, style: AuroraType.helper),
          ],
        ),
        if (onDelete != null) ...[
          SizedBox(height: a.of(AuroraSpacing.space9)),
          AuroraPressable(
            onTap: onDelete,
            semanticLabel: PhasesCopy.deleteThis,
            enforceTouchTarget: true,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: a.of(AuroraSpacing.space7),
              ),
              child: Text(
                PhasesCopy.deleteThis,
                textAlign: TextAlign.center,
                style: AuroraType.buttonSm.copyWith(
                  color: AuroraColors.coralDeep,
                ),
              ),
            ),
          ),
          SizedBox(height: a.of(AuroraSpacing.space1)),
          Text(
            PhasesCopy.deleteNote,
            textAlign: TextAlign.center,
            style: AuroraType.helper,
          ),
        ],
      ],
    );
  }
}
