import '../models/project_document_link.dart';

/// Contractors with no contract on file.
abstract final class MissingContractsService {
  /// [contractors] are `project_contractors` rows (with `emergency_contacts`
  /// nested); [contractLinks] are the project's live `contract` document
  /// links; [liveDocumentIds] the contractors' `linked_document_id`s that
  /// still exist. A deleted contract counts as missing.
  static List<MissingPaperwork> find({
    required List<Map<String, dynamic>> contractors,
    required List<Map<String, dynamic>> contractLinks,
    required Set<String> liveDocumentIds,
  }) {
    final missing = <MissingPaperwork>[];
    for (final c in contractors) {
      final linked = c['linked_document_id'] as String?;
      if (linked != null && liveDocumentIds.contains(linked)) continue;
      final contactId = c['contact_id'] as String?;
      if (contactId != null &&
          contractLinks.any((l) => l['contact_id'] == contactId)) {
        continue;
      }
      final contact = c['emergency_contacts'] as Map<String, dynamic>?;
      final who = (contact?['company_name'] ?? contact?['name']) as String?;
      missing.add(
        MissingPaperwork(
          kind: 'contract',
          title: who == null ? 'Contract' : 'Contract with $who',
          projectContractorId: c['id'] as String,
          amount: (c['contract_amount'] as num?)?.toDouble(),
        ),
      );
    }
    return missing;
  }
}
