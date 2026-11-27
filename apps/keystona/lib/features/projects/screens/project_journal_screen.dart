import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_chip.dart';
import '../../../core/widgets/aurora/aurora_resort_list.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/widgets/aurora/aurora_row_transition.dart';
import '../../../core/widgets/aurora/aurora_swipe_delete.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../emergency/providers/online_status_provider.dart';
import '../models/project_budget_item.dart';
import '../models/project_document_link.dart';
import '../models/project_journal_note.dart';
import '../models/project_phase.dart';
import '../models/project_photo.dart';
import '../notes_copy.dart';
import '../presenters/contractor_presenter.dart';
import '../presenters/note_presenter.dart';
import '../presenters/projdoc_format.dart';
import '../presenters/projdoc_presenter.dart';
import '../project_people_routes.dart';
import '../providers/project_contractors_provider.dart';
import '../providers/project_documents_provider.dart';
import '../providers/project_journal_provider.dart';
import '../providers/project_photos_repository_provider.dart';
import '../providers/projdoc_lookup_provider.dart';
import '../services/project_status_service.dart';
import '../widgets/note_card.dart';
import '../widgets/note_composer.dart';
import '../widgets/note_edit_sheet.dart';
import '../widgets/note_skeleton.dart';
import '../widgets/projdoc_header.dart';
import '../widgets/projdoc_online.dart';
import '../widgets/projdoc_page.dart';
import '../widgets/projdoc_top_bar.dart';
import '../../../core/theme/aurora_motion.dart';
import '../../../core/widgets/aurora/aurora_glide_group.dart';

/// A project's notes (kit 5.19): a quick composer, filter chips, and cards
/// with the kind, phase, photos and links to a contractor or document.
class ProjectJournalScreen extends ConsumerStatefulWidget {
  const ProjectJournalScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectJournalScreen> createState() =>
      _ProjectJournalScreenState();
}

class _ProjectJournalScreenState extends ConsumerState<ProjectJournalScreen> {
  NoteFilter _filter = NoteFilter.all;
  final Set<String> _open = {};

  /// Notes deleted here, kept (hidden) until Undo or the screen closes so the
  /// list can collapse the row instead of dropping it (B9).
  final Map<String, ProjectJournalNote> _deleted = {};

  /// Bumped when a hidden row comes back, so its swipe state starts fresh.
  int _swipeGen = 0;

  /// The note just posted: it grows in and flashes lime (B4).
  String? _newId;

  String get _pid => widget.projectId;

  ProjectJournalNotifier get _notifier =>
      ref.read(projectJournalProvider(_pid).notifier);

  bool _online() =>
      ProjdocOnline.ensure(context, ref, NotesCopy.needsConnection);

  void _failed() {
    if (mounted) SnackbarService.showError(context, NotesCopy.saveFailed);
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(ProjectPeopleRoutes.project(_pid));
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(projdocPhasesProvider(_pid));
    ref.invalidate(notePhotosProvider(_pid));
    await _notifier.refresh();
  }

  Future<bool> _post(NoteDraft draft) async {
    if (!_online()) return false;
    final parts = NotePresenter.split(draft.text);
    try {
      final created = await _notifier.add(
        content: parts.content,
        title: parts.title,
        noteKind: draft.kind,
        phaseId: draft.phaseId,
      );
      if (mounted) setState(() => _newId = created.id);
      await _uploadPhotos(created, draft);
      return true;
    } catch (_) {
      _failed();
      return false;
    }
  }

  /// Photos are a secondary write: the note is already saved.
  Future<void> _uploadPhotos(ProjectJournalNote note, NoteDraft draft) async {
    if (draft.photos.isEmpty) return;
    final repo = ref.read(projectPhotosRepositoryProvider);
    try {
      for (final file in draft.photos) {
        await repo.uploadPhoto(
          _pid,
          bytes: await file.readAsBytes(),
          fileName: file.uri.pathSegments.last,
          noteId: note.id,
          phaseId: draft.phaseId,
          takenAt: DateTime.now(),
        );
      }
      ref.invalidate(notePhotosProvider(_pid));
    } catch (_) {
      _failed();
    }
  }

  Future<void> _edit(ProjectJournalNote note) async {
    if (!_online()) return;
    final phases =
        ref.read(projdocPhasesProvider(_pid)).value ?? const <ProjectPhase>[];
    final contractors =
        ref.read(projectContractorsProvider(_pid)).value?.contractors ??
        const [];
    final links = ref.read(projectDocumentsProvider(_pid)).value ?? const [];
    await NoteEditSheet.show(
      context,
      note: note,
      phases: phases,
      contractors: [
        for (final c in contractors)
          NoteOption(c.contactId, ContractorPresenter.title(c)),
      ],
      documents: [
        for (final l in links) NoteOption(l.documentId, l.documentName),
      ],
      onSave: (values) async {
        try {
          await _notifier.edit(note.id, values);
          return true;
        } catch (_) {
          _failed();
          return false;
        }
      },
      onDelete: () => _delete(note),
    );
  }

  Future<bool> _delete(ProjectJournalNote note) async {
    final notifier = _notifier;
    final messenger = context;
    setState(() => _deleted[note.id] = note);
    try {
      final removed = await notifier.delete(note.id);
      if (messenger.mounted) {
        SnackbarService.showUndo(
          messenger,
          message: NotesCopy.deletedSnack(NotePresenter.displayTitle(removed)),
          duration: AuroraMotion.undoDelete,
          onUndo: () async {
            await notifier.restore(removed.id);
            _bringBack(removed.id);
          },
        );
      }
      return true;
    } catch (_) {
      _bringBack(note.id);
      _failed();
      return false;
    }
  }

  void _bringBack(String id) {
    if (!mounted) return;
    setState(() {
      _deleted.remove(id);
      _swipeGen++;
    });
  }

  Future<void> _write(Future<void> Function() action) async {
    if (!_online()) return;
    try {
      await action();
    } catch (_) {
      _failed();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(onlineStatusProvider);
    final project = ref.watch(projdocProjectProvider(_pid)).value;
    final async = ref.watch(projectJournalProvider(_pid));
    final notes = async.value;
    final phases =
        ref.watch(projdocPhasesProvider(_pid)).value ?? const <ProjectPhase>[];
    final a = context.aurora;
    return ProjdocPage(
      onRefresh: _refresh,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProjdocTopBar(backLabel: project?.name ?? '', onBack: _back),
            SizedBox(height: a.of(AuroraSpacing.space3)),
            ProjdocHeader(
              eyebrow: project?.name ?? '',
              title: NotesCopy.title,
              meta: notes == null
                  ? null
                  : NotesCopy.counts(
                      notes.length,
                      NotePresenter.decisions(notes),
                      NotePresenter.openFollowUps(notes),
                    ),
            ),
          ],
        ),
        NoteComposer(
          phases: phases,
          defaultPhaseId: ProjectStatusService.currentPhase(phases)?.id,
          onPost: _post,
        ),
        ..._body(async, notes, phases),
      ],
    );
  }

  List<Widget> _body(
    AsyncValue<List<ProjectJournalNote>> async,
    List<ProjectJournalNote>? notes,
    List<ProjectPhase> phases,
  ) {
    if (async.hasError && notes == null) {
      return [
        ErrorView(message: NotesCopy.loadError, onRetry: _notifier.refresh),
      ];
    }
    return [
      AuroraSkeletonSwitcher(
        loading: notes == null,
        skeleton: const NoteSkeleton(),
        child: notes == null ? const SizedBox.shrink() : _loaded(notes, phases),
      ),
    ];
  }

  Widget _loaded(List<ProjectJournalNote> notes, List<ProjectPhase> phases) {
    final a = context.aurora;
    if (notes.isEmpty) {
      return const AuroraRevealItem(
        index: 0,
        child: EmptyState(
          icon: Icons.sticky_note_2_outlined,
          title: NotesCopy.emptyTitle,
          subtitle: NotesCopy.emptyBody,
        ),
      );
    }
    final photos =
        ref.watch(notePhotosProvider(_pid)).value ??
        const <String, List<ProjectPhoto>>{};
    final withPhotos = {
      for (final e in photos.entries)
        if (e.value.isNotEmpty) e.key,
    };
    final shown = NotePresenter.filtered(notes, _filter, withPhotos);
    final shownIds = {for (final n in shown) n.id};
    final ids = {for (final n in notes) n.id};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraRevealItem(index: 0, child: _filters()),
        SizedBox(height: a.of(AuroraSpacing.space5)),
        if (shown.isEmpty) Text(_emptyFilterText(), style: AuroraType.body),
        AuroraRevealItem(
          index: 1,
          child: _cards(
            [
              ...notes,
              for (final d in _deleted.values)
                if (!ids.contains(d.id)) d,
            ],
            shownIds,
            phases,
            photos,
          ),
        ),
      ],
    );
  }

  String _emptyFilterText() => switch (_filter) {
    NoteFilter.decisions => NotesCopy.filterEmptyDecisions,
    NoteFilter.followUp => NotesCopy.filterEmptyFollowUp,
    _ => NotesCopy.filterEmptyPhotos,
  };

  Widget _filters() {
    final a = context.aurora;
    const labels = {
      NoteFilter.all: NotesCopy.filterAll,
      NoteFilter.decisions: NotesCopy.filterDecisions,
      NoteFilter.followUp: NotesCopy.filterFollowUp,
      NoteFilter.photos: NotesCopy.filterPhotos,
    };
    return AuroraGlideGroup<NoteFilter>(
      values: NoteFilter.values,
      selected: _filter,
      onChanged: (f) => setState(() => _filter = f),
      spacing: a.of(AuroraSpacing.space3),
      runSpacing: a.of(AuroraSpacing.space3),
      semanticLabelOf: (f) => labels[f]!,
      itemBuilder: (context, f, selected) =>
          FilterPillFace(label: labels[f]!, selected: selected),
    );
  }

  Widget _cards(
    List<ProjectJournalNote> all,
    Set<String> shownIds,
    List<ProjectPhase> phases,
    Map<String, List<ProjectPhoto>> photos,
  ) {
    final a = context.aurora;
    final contractors =
        ref.watch(projectContractorsProvider(_pid)).value?.contractors ??
        const [];
    final links =
        ref.watch(projectDocumentsProvider(_pid)).value ??
        const <ProjectDocumentLink>[];
    final items =
        ref.watch(projdocBudgetItemsProvider(_pid)).value ??
        const <ProjectBudgetItem>[];
    final byReceipt = ProjdocPresenter.itemsByReceipt(items);
    // C9: every note stays in the tree, the filter decides which show.
    return AuroraResortList<ProjectJournalNote>(
      items: all,
      keyOf: (n) => n.id,
      isVisible: (n) => shownIds.contains(n.id) && !_deleted.containsKey(n.id),
      builder: (context, n) => Padding(
        padding: EdgeInsets.only(bottom: a.of(AuroraSpacing.space5)),
        child: AuroraRowEnterOnce(
          active: n.id == _newId,
          child: AuroraSwipeToDelete(
            key: ValueKey('${n.id}#$_swipeGen'),
            confirm: () async => true,
            onDeleted: () => _delete(n),
            child: NoteCard(
              note: n,
              expanded: _open.contains(n.id),
              phaseName: _phase(phases, n.phaseId)?.name,
              phaseStatus: _phase(phases, n.phaseId)?.status ?? 'planning',
              photos: photos[n.id] ?? const [],
              links: [
                for (final c in contractors)
                  if (c.contactId == n.contactId)
                    NoteLinkData(
                      ContractorPresenter.title(c),
                      () => context.push(
                        ProjectPeopleRoutes.contractor(_pid, c.id),
                      ),
                    ),
                for (final l in links)
                  if (l.documentId == n.documentId)
                    NoteLinkData(
                      _docLabel(l, byReceipt[l.documentId]),
                      () => context.push(ProjectPeopleRoutes.documents(_pid)),
                    ),
              ],
              onToggle: () => setState(() {
                if (!_open.add(n.id)) _open.remove(n.id);
              }),
              onEdit: () => _edit(n),
              onPin: () => _write(() => _notifier.setPinned(n.id, !n.isPinned)),
              onToggleDone: () => _write(
                () => _notifier.setFollowUpDone(n.id, n.followUpDoneAt == null),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static ProjectPhase? _phase(List<ProjectPhase> phases, String? id) {
    if (id == null) return null;
    for (final p in phases) {
      if (p.id == id) return p;
    }
    return null;
  }

  static String _docLabel(ProjectDocumentLink l, ProjectBudgetItem? item) {
    final type = DocumentLinkTypes.labelFor(l.linkType);
    return item == null ? type : '$type · ${ProjdocFormat.money(item.amount)}';
  }
}
