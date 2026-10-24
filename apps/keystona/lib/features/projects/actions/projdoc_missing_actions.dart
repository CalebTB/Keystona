import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/project_document_link.dart';
import '../providers/project_budget_repository_provider.dart';
import '../providers/project_contractors_repository_provider.dart';
import '../providers/project_documents_repository_provider.dart';

/// Ties a freshly added document to the paperwork that was missing: the
/// receipt of a purchase or store trip, or a contractor's contract. The
/// document is also linked to the project with the matching type.
abstract final class ProjdocMissingActions {
  static Future<void> attach(
    WidgetRef ref,
    String projectId,
    MissingPaperwork missing,
    String documentId,
  ) async {
    final documents = ref.read(projectDocumentsRepositoryProvider);
    if (missing.kind == 'contract') {
      final contractors = ref.read(projectContractorsRepositoryProvider);
      final id = missing.projectContractorId;
      final contractor = id == null ? null : await contractors.getContractor(id);
      await documents.linkDocument(
        projectId,
        documentId,
        linkType: 'contract',
        contactId: contractor?.contactId,
      );
      // Secondary write: the link above already holds the contract.
      if (id != null) {
        try {
          await contractors.updateContractor(id, {'linked_document_id': documentId});
        } catch (_) {}
      }
      return;
    }
    final budget = ref.read(projectBudgetRepositoryProvider);
    await documents.linkDocument(projectId, documentId, linkType: 'receipt');
    final itemId = missing.itemId;
    final tripId = missing.tripId;
    if (itemId != null) {
      await budget.attachReceipt(itemId, documentId);
    } else if (tripId != null) {
      await budget.setTripReceipt(tripId, documentId);
    }
  }
}
