import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_photos.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_button.dart';
import '../../../core/widgets/aurora/save_flow.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_skeleton_card.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../models/project.dart';
import '../models/project_phase.dart';
import '../models/project_photo.dart';
import '../photo_paths.dart';
import '../photos_copy.dart';
import '../providers/photo_context_provider.dart';
import '../providers/photo_pairs_provider.dart';
import '../providers/project_photos_provider.dart';
import '../services/pair_draft.dart';
import '../services/photo_format.dart';
import '../services/photo_grouping_service.dart';
import '../widgets/photos/pair_line_up_step.dart';
import '../widgets/photos/pair_maker_header.dart';
import '../widgets/photos/pair_pick_step.dart';
import '../widgets/photos/pair_step_bar.dart';
import '../widgets/photos/photo_actions.dart';

/// Make a pair in three steps: BEFORE, AFTER, LINE UP. With [pairId] it edits
/// that pair: a pending one starts at AFTER, a finished one at LINE UP (the
/// kit's PairAlign is this same screen at its last step).
///
/// Routes: /projects/:projectId/photos/pairs/new and
/// /projects/:projectId/photos/pairs/:pairId/edit
class PairMakerScreen extends ConsumerStatefulWidget {
  const PairMakerScreen({super.key, required this.projectId, this.pairId});

  final String projectId;
  final String? pairId;

  @override
  ConsumerState<PairMakerScreen> createState() => _PairMakerScreenState();
}

class _PairMakerScreenState extends ConsumerState<PairMakerScreen> {
  final _name = TextEditingController();
  PairDraft _draft = const PairDraft();
  double _position = AuroraPhotosSizes.fadeStart / AuroraPhotosSizes.fadeMax;
  double _fade = AuroraPhotosSizes.fadeStart;
  bool _seeded = false;
  bool _saving = false;
  SaveStatus _status = SaveStatus.idle;

  String get _id => widget.projectId;
  bool get _editing => widget.pairId != null;

  @override
  void initState() {
    super.initState();
    if (!_editing) _seeded = true;
    // Input is applied once: from the data already loaded, or when it lands.
    ref.listenManual(projectPhotosProvider(_id), (_, _) => _seed());
    ref.listenManual(projectPairsProvider(_id), (_, _) => _seed());
    WidgetsBinding.instance.addPostFrameCallback((_) => _seed());
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _seed() {
    if (_seeded || !mounted) return;
    final photos = ref.read(projectPhotosProvider(_id)).value;
    final pairs = ref.read(projectPairsProvider(_id)).value;
    if (photos == null || pairs == null) return;
    final pair = pairs.where((p) => p.id == widget.pairId).firstOrNull;
    if (pair == null) return;
    final byId = {for (final p in photos) p.id: p};
    final before = byId[pair.beforePhotoId];
    if (before == null) return;
    final after = pair.afterPhotoId == null ? null : byId[pair.afterPhotoId];
    _seeded = true;
    _name.text = pair.name ?? '';
    setState(() {
      _draft = PairDraft(
        step: after == null ? PairStep.after : PairStep.lineUp,
        before: before,
        after: after,
        name: pair.name ?? '',
      );
    });
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(PhotoPaths.photos(_id));
    }
  }

  void _pick(ProjectPhoto photo) => setState(() {
    _draft = _draft.step == PairStep.before
        ? _draft.pickBefore(photo)
        : _draft.pickAfter(photo);
  });

  Future<void> _takeAfter() async {
    final shot = await PhotoActions.takeAfter(context, _id);
    if (shot == null || !mounted) return;
    setState(() => _draft = _draft.pickAfter(shot, force: true));
  }

  Future<void> _go() async {
    if (_draft.step != PairStep.lineUp) {
      setState(() => _draft = _draft.next());
      return;
    }
    await _save();
  }

  Future<void> _save() async {
    final before = _draft.before;
    final after = _draft.after;
    if (_saving || before == null || after == null) return;
    if (!PhotoActions.ensureOnline(context)) return;
    final c = ProviderScope.containerOf(context, listen: false);
    final name = _draft.name.trim();
    setState(() => _saving = true);
    try {
      await runSave(
        context,
        onStatus: (st) {
          if (mounted) setState(() => _status = st);
        },
        save: () async {
          final pairs = c.read(projectPairsProvider(_id).notifier);
          if (_editing) {
            await pairs.edit(widget.pairId!, {
              'name': name,
              'before_photo_id': before.id,
              'after_photo_id': after.id,
            });
          } else {
            await pairs.create(
              beforePhotoId: before.id,
              afterPhotoId: after.id,
              name: name,
            );
          }
          // The pair tags its photos before / after.
          c.invalidate(projectPhotosProvider(_id));
          if (_draft.cover && mounted) {
            await PhotoActions.setCover(context, _id, after);
          }
          return SaveOutcome.saved;
        },
        onDone: () {
          SnackbarService.showSuccess(context, PhotosCopy.pairSaved);
          _leave();
        },
      );
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        SnackbarService.showError(context, PhotosCopy.saveFailed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final photos = ref.watch(projectPhotosProvider(_id));
    final phases = ref.watch(photoPhasesProvider(_id)).value ?? const [];
    final project = ref.watch(photoProjectProvider(_id)).value;
    final list = photos.value;
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: Column(
          children: [
            PairMakerHeader(
              actionLabel: _draft.step == PairStep.lineUp
                  ? PhotosCopy.savePair
                  : PhotosCopy.next,
              canGo: _draft.canGo && !_saving,
              isSave: _draft.step == PairStep.lineUp,
              status: _status,
              onCancel: _leave,
              onGo: _go,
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
                        a.of(AuroraSpacing.space9) +
                            MediaQuery.viewInsetsOf(context).bottom,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PairStepBar(step: _draft.step),
                          SizedBox(height: a.of(AuroraSpacing.space8)),
                          _step(list, photos.hasError, phases, project),
                        ],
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

  Widget _step(
    List<ProjectPhoto>? list,
    bool failed,
    List<ProjectPhase> phases,
    Project? project,
  ) {
    if (list == null) {
      return failed
          ? ErrorView(
              message: PhotosCopy.loadError,
              onRetry: () => ref.invalidate(projectPhotosProvider(_id)),
            )
          : AspectRatio(
              aspectRatio: AuroraPhotosSizes.previewAspect,
              child: const LoadingSkeletonCard(height: double.infinity),
            );
    }
    final start = PhotoGroupingService.projectStart(
      actualStart: project?.actualStartDate,
      plannedStart: project?.plannedStartDate,
      photos: list,
    );
    final before = _draft.before;
    final after = _draft.after;
    int? dayOf(ProjectPhoto? p) =>
        p == null ? null : PhotoFormat.dayNumber(start, p.date);
    if (_draft.step == PairStep.lineUp && before != null && after != null) {
      final b = PhotoGroupingService.phaseName(before.phaseId, phases);
      final f = PhotoGroupingService.phaseName(after.phaseId, phases);
      return PairLineUpStep(
        before: before,
        after: after,
        beforeDay: dayOf(before)!,
        afterDay: dayOf(after)!,
        gapText: PhotosCopy.daysApart(
          PhotoFormat.daysBetween(before.date, after.date),
        ),
        phaseText: b == f ? b : '$b → $f',
        mode: _draft.mode,
        position: _position,
        fade: _fade,
        nameController: _name,
        cover: _draft.cover,
        onMode: (m) => setState(() => _draft = _draft.copyWith(mode: m)),
        onPosition: (v) => setState(() => _position = v),
        onFade: (v) => setState(() => _fade = v),
        onName: (v) => setState(() => _draft = _draft.copyWith(name: v)),
        onCover: (v) => setState(() => _draft = _draft.copyWith(cover: v)),
        onChangePhotos: () =>
            setState(() => _draft = _draft.goTo(PairStep.after)),
      );
    }
    return PairPickStep(
      draft: _draft,
      sections: PhotoGroupingService.sections(list, phases),
      beforeDay: dayOf(before),
      afterDay: dayOf(after),
      onPick: _pick,
      onEditBefore: () => setState(() => _draft = _draft.goTo(PairStep.before)),
      onEditAfter: () => setState(() => _draft = _draft.goTo(PairStep.after)),
      onTakeAfter: _takeAfter,
    );
  }
}
