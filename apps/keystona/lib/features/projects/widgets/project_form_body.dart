import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_text_field.dart';
import '../../../core/widgets/photo_picker.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../../core/widgets/upgrade_sheet.dart';
import '../../../services/providers/service_providers.dart';
import '../../home_profile/providers/appliances_provider.dart';
import '../../home_profile/providers/systems_provider.dart';
import '../models/project.dart';
import '../presenters/project_form_values.dart';
import '../presenters/project_routes.dart';
import '../projects_copy.dart';
import '../providers/project_actions_provider.dart';
import '../providers/project_photos_repository_provider.dart';
import '../repositories/project_photos_repository.dart';
import '../repositories/projects_repository.dart';
import 'project_choice_chips.dart';
import 'project_date_picker.dart';
import 'project_form_budget.dart';
import 'project_form_dates.dart';
import 'project_form_header.dart';
import 'project_form_link.dart';
import 'invalid_save_target.dart';
import 'project_form_phases.dart';
import 'project_form_photo_row.dart';
import 'project_link_sheet.dart';
import '../../../core/widgets/aurora/aurora_button.dart';

/// The New project / Edit project form: header, fields and the save flow.
///
/// New: photos, kind, who, dates, budget with cushion, the phase template
/// and the link. Edit: the same without photos, cushion and phases (those
/// are managed on the project).
class ProjectFormBody extends ConsumerStatefulWidget {
  const ProjectFormBody({super.key, this.existing, this.initialType});

  final Project? existing;

  /// A type tile's `project_type` when started from the empty showcase.
  final String? initialType;

  @override
  ConsumerState<ProjectFormBody> createState() => _ProjectFormBodyState();
}

class _ProjectFormBodyState extends ConsumerState<ProjectFormBody> {
  late ProjectFormValues _v = widget.existing != null
      ? ProjectFormValues.fromProject(widget.existing!)
      : ProjectFormValues.fromType(widget.initialType);
  late final _name = TextEditingController(text: _v.name);
  late final _budget = TextEditingController(text: _v.budgetText);
  File? _cover;
  File? _before;
  SaveStatus _status = SaveStatus.idle;
  final _formKey = GlobalKey<FormState>();
  final _nameSlot = InvalidSaveSlot();
  final _datesSlot = InvalidSaveSlot();
  final _budgetSlot = InvalidSaveSlot();
  bool _tried = false;

  bool get _editing => widget.existing != null;

  @override
  void dispose() {
    _name.dispose();
    _budget.dispose();
    _nameSlot.dispose();
    _datesSlot.dispose();
    _budgetSlot.dispose();
    super.dispose();
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.projects);
    }
  }

  Future<void> _pickDate({required bool start}) async {
    final initial = start ? _v.start : (_v.end ?? _v.start);
    final picked = await ProjectDatePicker.show(context, initial: initial);
    if (picked == null || !mounted) return;
    setState(
      () => _v = start ? _v.copyWith(start: picked) : _v.copyWith(end: picked),
    );
  }

  Future<void> _pickPhoto({required bool cover}) async {
    final file = await PhotoPicker.showPicker(context);
    if (file == null || !mounted) return;
    setState(() => cover ? _cover = file : _before = file);
  }

  Future<void> _pickLink() async {
    final choice = await ProjectLinkSheet.show(
      context,
      hasLink: _v.systemId != null || _v.applianceId != null,
    );
    if (choice == null || !mounted) return;
    setState(() {
      _v = choice.isRemove
          ? _v.copyWith(systemId: null, applianceId: null, linkLabel: null)
          : _v.copyWith(
              systemId: choice.systemId,
              applianceId: choice.applianceId,
              linkLabel: choice.label,
            );
    });
  }

  /// A6: Save was tapped with an invalid field. Show the errors, then shake
  /// and scroll to the first invalid one. Nothing is saved.
  void _rejectSave() {
    setState(() => _tried = true);
    _formKey.currentState?.validate();
    final slot = !_v.hasName
        ? _nameSlot
        : !_v.datesValid
        ? _datesSlot
        : _budgetSlot;
    slot.reveal(context);
  }

  Future<void> _save() async {
    if (_status == SaveStatus.saving) return;
    if (!_v.canSave) return _rejectSave();
    if (!(ref.read(isOnlineProvider).value ?? true)) {
      SnackbarService.showWarning(context, ProjectsCopy.needsConnection);
      return;
    }
    // Everything needed after the awaits is read first: the screen may close.
    final actions = ref.read(projectActionsProvider);
    final photos = ref.read(projectPhotosRepositoryProvider);
    String? createdId;
    try {
      await runSave(
        context,
        onStatus: (s) {
          if (mounted) setState(() => _status = s);
        },
        save: () async {
          if (_editing) {
            await actions.update(widget.existing!.id, _v.toUpdate());
            return SaveOutcome.saved;
          }
          final project = await actions.create(
            name: _v.name.trim(),
            projectType: _v.typeToSave,
            projectKind: _v.kind,
            workType: _v.who,
            plannedStartDate: _v.start,
            plannedEndDate: _v.end,
            estimatedBudget: _v.budget,
            cushionPercent: _v.effectiveCushion,
            systemId: _v.systemId,
            applianceId: _v.applianceId,
            phases: _v.phaseDrafts,
          );
          final uploaded = await _uploadPhotos(project.id, photos, actions);
          if (mounted && !uploaded) {
            SnackbarService.showWarning(
              context,
              ProjectsCopy.photoUploadFailed,
            );
          }
          createdId = project.id;
          return SaveOutcome.saved;
        },
        onDone: () {
          final id = createdId;
          if (id == null) {
            _leave();
          } else {
            context.pushReplacement(ProjectRoutes.detail(id));
          }
        },
      );
    } on ProjectLimitReachedException {
      if (!mounted) return;
      await UpgradeSheet.show(context, config: ProjectsCopy.limitSheet);
    } catch (_) {
      if (!mounted) return;
      SnackbarService.showError(context, ProjectsCopy.saveFailed);
    }
  }

  /// Uploads the picked photos; the first one picked becomes the cover.
  /// Returns false when any upload failed (the project is saved anyway).
  Future<bool> _uploadPhotos(
    String projectId,
    ProjectPhotosRepository photos,
    ProjectActions actions,
  ) async {
    var ok = true;
    String? coverPath;
    for (final entry in [
      (file: _cover, type: 'progress'),
      (file: _before, type: 'before'),
    ]) {
      final file = entry.file;
      if (file == null) continue;
      try {
        final photo = await photos.uploadPhoto(
          projectId,
          bytes: await file.readAsBytes(),
          fileName: file.uri.pathSegments.last,
          photoType: entry.type,
        );
        coverPath ??= photo.storagePath;
      } catch (_) {
        ok = false;
      }
    }
    if (coverPath != null) {
      try {
        await actions.setCover(projectId, coverPath);
      } catch (_) {
        ok = false;
      }
    }
    return ok;
  }

  /// The linked item's name: the one just picked, else looked up from the
  /// home's systems and appliances (when editing).
  String? _linkLabel() {
    if (_v.linkLabel != null) return _v.linkLabel;
    final systemId = _v.systemId;
    if (systemId != null) {
      final list = ref.watch(systemsProvider).value ?? const [];
      return list.where((s) => s.id == systemId).firstOrNull?.name;
    }
    final applianceId = _v.applianceId;
    if (applianceId != null) {
      final list = ref.watch(appliancesProvider).value ?? const [];
      return list.where((x) => x.id == applianceId).firstOrNull?.name;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the connectivity stream alive so the Save check can read it.
    ref.watch(isOnlineProvider);
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: Column(
          children: [
            ProjectFormHeader(
              title: _editing
                  ? ProjectsCopy.formTitleEdit
                  : ProjectsCopy.formTitleNew,
              onCancel: _leave,
              onSave: _status != SaveStatus.saving ? _save : null,
              status: _status,
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        a.of(AuroraSpacing.screenPadH),
                        a.of(AuroraSpacing.space7),
                        a.of(AuroraSpacing.screenPadH),
                        a.of(AuroraSpacing.space10),
                      ),
                      child: Material(
                        type: MaterialType.transparency,
                        child: Form(
                          key: _formKey,
                          autovalidateMode: _tried
                              ? AutovalidateMode.onUserInteraction
                              : AutovalidateMode.disabled,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (!_editing) ...[
                                ProjectFormPhotoRow(
                                  cover: _cover,
                                  before: _before,
                                  onPickCover: () => _pickPhoto(cover: true),
                                  onPickBefore: () => _pickPhoto(cover: false),
                                ),
                                gap,
                              ],
                              InvalidSaveTarget(
                                slot: _nameSlot,
                                child: AuroraTextField(
                                  label: ProjectsCopy.nameLabel,
                                  required: true,
                                  controller: _name,
                                  hintText: ProjectsCopy.nameHint,
                                  maxLength: AuroraProjectSizes.nameMaxLength,
                                  validator: (t) => (t ?? '').trim().isEmpty
                                      ? ProjectsCopy.nameRequired
                                      : null,
                                  onChanged: (t) =>
                                      setState(() => _v = _v.copyWith(name: t)),
                                ),
                              ),
                              gap,
                              ProjectChoiceChips<String>(
                                label: ProjectsCopy.kindLabel,
                                options: ProjectsCopy.kinds,
                                selected: _v.kind,
                                onChanged: (k) =>
                                    setState(() => _v = _v.copyWith(kind: k)),
                              ),
                              gap,
                              ProjectChoiceChips<String>(
                                label: ProjectsCopy.whoLabel,
                                options: ProjectsCopy.whos,
                                selected: _v.who,
                                onChanged: (w) =>
                                    setState(() => _v = _v.copyWith(who: w)),
                              ),
                              gap,
                              InvalidSaveTarget(
                                slot: _datesSlot,
                                child: ProjectFormDates(
                                  start: _v.start,
                                  end: _v.end,
                                  onPickStart: () => _pickDate(start: true),
                                  onPickEnd: () => _pickDate(start: false),
                                  durationLabel: _v.durationLabel,
                                  errorLabel: _v.datesValid
                                      ? null
                                      : ProjectsCopy.endBeforeStart,
                                ),
                              ),
                              gap,
                              InvalidSaveTarget(
                                slot: _budgetSlot,
                                child: ProjectFormBudget(
                                  controller: _budget,
                                  cushion: _v.cushion,
                                  cushionHelp: _v.cushionHelp,
                                  showCushion: !_editing,
                                  error: _v.budgetValid
                                      ? null
                                      : ProjectsCopy.budgetInvalid,
                                  onTotalChanged: (t) => setState(
                                    () => _v = _v.copyWith(budgetText: t),
                                  ),
                                  onCushion: (c) => setState(
                                    () => _v = _v.copyWith(cushion: c),
                                  ),
                                ),
                              ),
                              if (!_editing) ...[
                                gap,
                                ProjectFormPhases(
                                  rows: _v.phaseRows,
                                  help: _v.phaseHelp,
                                ),
                              ],
                              gap,
                              ProjectFormLink(
                                label: _linkLabel(),
                                onPick: _pickLink,
                              ),
                            ],
                          ),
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
    );
  }
}
