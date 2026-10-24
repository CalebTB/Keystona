import '../models/project_document_link.dart';

/// Data access for documents linked to a project (`project_documents`; the
/// documents themselves live in the Docs feature). Links are hard deleted;
/// Undo = [restoreLink].
abstract interface class ProjectDocumentsRepository {
  /// Links newest first, each with the document's name, type name and date.
  Future<List<ProjectDocumentLink>> listLinks(String projectId);

  /// Links one document (`linked_by` = the user). A second link of the same
  /// document to the same project throws.
  Future<ProjectDocumentLink> linkDocument(
    String projectId,
    String documentId, {
    String linkType = 'general',
    String? contactId,
  });

  /// Links several documents at once (the sheet's "Link 2 documents").
  Future<List<ProjectDocumentLink>> linkDocuments(
    String projectId,
    List<({String documentId, String linkType})> documents,
  );

  Future<ProjectDocumentLink> updateLinkType(String linkId, String linkType);

  /// Removes the link only; the document stays in Docs.
  Future<void> unlink(String linkId);

  /// Undo of [unlink] (re-insert with the old id).
  Future<ProjectDocumentLink> restoreLink(ProjectDocumentLink link);

  /// The property's documents for the Link sheet, name order, with the ones
  /// already on this project flagged. [search] matches the name; [linkType]
  /// ('receipt', 'permit', 'contract', 'warranty') filters by document type
  /// name.
  Future<List<ProjectDocumentCandidate>> candidateDocuments(
    String projectId, {
    String? search,
    String? linkType,
  });

  /// Purchases without a receipt and contractors without a contract.
  Future<List<MissingPaperwork>> missingPaperwork(String projectId);
}
