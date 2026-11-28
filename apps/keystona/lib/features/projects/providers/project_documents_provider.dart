import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/project_budget_item.dart';
import '../models/project_document_link.dart';
import '../repositories/project_documents_repository.dart';
import 'project_budget_repository_provider.dart';
import 'project_documents_repository_provider.dart';

part 'project_documents_provider.g.dart';

/// Documents linked to one project, newest first, with optimistic writes.
///
/// A link is removed with a hard delete; Undo re-inserts it with its old id.
/// A failed write puts the old list back and rethrows.
@riverpod
class ProjectDocumentsNotifier extends _$ProjectDocumentsNotifier {
  @override
  Future<List<ProjectDocumentLink>> build(String projectId) =>
      ref.watch(projectDocumentsRepositoryProvider).listLinks(projectId);

  ProjectDocumentsRepository get _repo =>
      ref.read(projectDocumentsRepositoryProvider);

  /// Pull-to-refresh and retry; the old list stays while loading.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  /// Links several documents at once and reloads the list (the rows need
  /// the document names the repository joins in).
  Future<void> linkAll(
    List<({String documentId, String linkType})> documents,
  ) async {
    if (documents.isEmpty) return;
    await _repo.linkDocuments(projectId, documents);
    if (!ref.mounted) return;
    ref.invalidateSelf();
    await future;
  }

  /// Links one document with the given type.
  Future<void> link(String documentId, String linkType) =>
      linkAll([(documentId: documentId, linkType: linkType)]);

  Future<void> changeType(String linkId, String linkType) async {
    final before = state.value;
    if (before == null) return;
    state = AsyncData([
      for (final l in before)
        if (l.id == linkId) l.copyWith(linkType: linkType) else l,
    ]);
    try {
      await _repo.updateLinkType(linkId, linkType);
    } catch (_) {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }

  /// Removes the link only (the document stays in Docs); returns it for Undo.
  Future<ProjectDocumentLink> unlink(String linkId) async {
    final before = state.value;
    final link = before?.where((l) => l.id == linkId).firstOrNull;
    if (before == null || link == null) {
      throw StateError('Link is not loaded.');
    }
    state = AsyncData([
      for (final l in before)
        if (l.id != linkId) l,
    ]);
    try {
      await _repo.unlink(linkId);
    } catch (_) {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
    return link;
  }

  /// Undo of [unlink].
  Future<void> restore(ProjectDocumentLink link) async {
    final back = await _repo.restoreLink(link);
    if (!ref.mounted) return;
    final now = state.value ?? const <ProjectDocumentLink>[];
    state = AsyncData(
      [...now.where((l) => l.id != back.id), back]
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
    );
  }
}

/// Budget lines of the project: a receipt row shows the purchase behind it
/// (amount, what, paid or not) and the Missing card counts lines without one.
@riverpod
Future<List<ProjectBudgetItem>> projdocBudgetItems(Ref ref, String projectId) =>
    ref.watch(projectBudgetRepositoryProvider).items(projectId);

/// Purchases without a receipt and contractors without a contract.
@riverpod
Future<List<MissingPaperwork>> projdocMissing(Ref ref, String projectId) =>
    ref.watch(projectDocumentsRepositoryProvider).missingPaperwork(projectId);

/// The property's documents for the Link documents sheet, with the ones
/// already on this project flagged. Filtering by chip and search happens on
/// the screen's copy of the list.
@riverpod
Future<List<ProjectDocumentCandidate>> projdocCandidates(
  Ref ref,
  String projectId,
) =>
    ref.watch(projectDocumentsRepositoryProvider).candidateDocuments(projectId);
