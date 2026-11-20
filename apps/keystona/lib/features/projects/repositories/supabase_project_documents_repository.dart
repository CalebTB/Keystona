import '../models/project_budget_item.dart';
import '../models/project_document_link.dart';
import '../models/project_trip.dart';
import '../services/missing_contracts_service.dart';
import '../services/project_budget_service.dart';
import 'project_documents_repository.dart';
import 'projects_columns.dart';
import 'projects_supabase_context.dart';

class SupabaseProjectDocumentsRepository implements ProjectDocumentsRepository {
  SupabaseProjectDocumentsRepository(this._ctx);

  final ProjectsContext _ctx;

  ProjectDocumentLink _fromRow(Map<String, dynamic> raw) {
    final doc = raw['documents'] as Map<String, dynamic>?;
    final type = doc?['document_types'] as Map<String, dynamic>?;
    return ProjectDocumentLink(
      id: raw['id'] as String,
      projectId: raw['project_id'] as String,
      documentId: raw['document_id'] as String,
      linkType: raw['link_type'] as String,
      linkedBy: raw['linked_by'] as String,
      contactId: raw['contact_id'] as String?,
      createdAt: DateTime.parse(raw['created_at'] as String),
      documentName: doc?['name'] as String? ?? 'Unknown',
      documentTypeName: type?['name'] as String?,
      documentCreatedAt: doc?['created_at'] == null
          ? null
          : DateTime.parse(doc!['created_at'] as String),
    );
  }

  @override
  Future<List<ProjectDocumentLink>> listLinks(String projectId) async {
    final rows = await _ctx.client
        .from('project_documents')
        .select(ProjectsColumns.documentLink)
        .eq('project_id', projectId)
        // The link survives soft_delete_document; a dead document is no link.
        .isFilter('documents.deleted_at', null)
        .order('created_at', ascending: false);
    return ProjectsContext.rows(rows).map(_fromRow).toList();
  }

  Map<String, dynamic> _insertRow(
    String projectId,
    String documentId,
    String linkType,
    String? contactId,
  ) => {
    'project_id': projectId,
    'document_id': documentId,
    'link_type': linkType,
    'linked_by': _ctx.userId(),
    'contact_id': contactId,
  };

  @override
  Future<ProjectDocumentLink> linkDocument(
    String projectId,
    String documentId, {
    String linkType = 'general',
    String? contactId,
  }) async {
    final row = await _ctx.client
        .from('project_documents')
        .insert(_insertRow(projectId, documentId, linkType, contactId))
        .select(ProjectsColumns.documentLink)
        .single();
    return _fromRow(row);
  }

  @override
  Future<List<ProjectDocumentLink>> linkDocuments(
    String projectId,
    List<({String documentId, String linkType})> documents,
  ) async {
    if (documents.isEmpty) return [];
    final rows = await _ctx.client
        .from('project_documents')
        .insert([
          for (final d in documents)
            _insertRow(projectId, d.documentId, d.linkType, null),
        ])
        .select(ProjectsColumns.documentLink);
    return ProjectsContext.rows(rows).map(_fromRow).toList();
  }

  @override
  Future<ProjectDocumentLink> updateLinkType(
    String linkId,
    String linkType,
  ) async {
    final row = await _ctx.client
        .from('project_documents')
        .update({'link_type': linkType})
        .eq('id', linkId)
        .select(ProjectsColumns.documentLink)
        .single();
    return _fromRow(row);
  }

  @override
  Future<void> unlink(String linkId) async {
    await _ctx.client.from('project_documents').delete().eq('id', linkId);
  }

  @override
  Future<ProjectDocumentLink> restoreLink(ProjectDocumentLink link) async {
    final row = await _ctx.client
        .from('project_documents')
        .insert({
          'id': link.id,
          ..._insertRow(
            link.projectId,
            link.documentId,
            link.linkType,
            link.contactId,
          ),
        })
        .select(ProjectsColumns.documentLink)
        .single();
    return _fromRow(row);
  }

  static const _typeWords = {
    'receipt': 'receipt',
    'permit': 'permit',
    'contract': 'contract',
    'warranty': 'warrant',
  };

  @override
  Future<List<ProjectDocumentCandidate>> candidateDocuments(
    String projectId, {
    String? search,
    String? linkType,
  }) async {
    final propertyId = await _ctx.propertyIdOrNull();
    if (propertyId == null) return [];
    final results = await Future.wait([
      _ctx.client
          .from('documents')
          .select('id, name, created_at, document_types(name)')
          .eq('property_id', propertyId)
          .isFilter('deleted_at', null)
          .order('name', ascending: true),
      _ctx.client
          .from('project_documents')
          .select('document_id, link_type')
          .eq('project_id', projectId),
    ]);
    final linked = {
      for (final r in ProjectsContext.rows(results[1]))
        r['document_id'] as String: r['link_type'] as String,
    };
    final q = search?.trim().toLowerCase() ?? '';
    final word = linkType == null ? null : _typeWords[linkType];
    final out = <ProjectDocumentCandidate>[];
    for (final r in ProjectsContext.rows(results[0])) {
      final name = r['name'] as String;
      final typeName =
          (r['document_types'] as Map<String, dynamic>?)?['name'] as String?;
      if (q.isNotEmpty && !name.toLowerCase().contains(q)) continue;
      if (word != null && !(typeName ?? '').toLowerCase().contains(word)) {
        continue;
      }
      out.add(
        ProjectDocumentCandidate(
          id: r['id'] as String,
          name: name,
          typeName: typeName,
          createdAt: r['created_at'] == null
              ? null
              : DateTime.parse(r['created_at'] as String),
          linkedAs: linked[r['id']],
        ),
      );
    }
    return out;
  }

  @override
  Future<List<MissingPaperwork>> missingPaperwork(String projectId) async {
    final results = await Future.wait([
      _ctx.client
          .from('project_budget_items')
          .select(ProjectsColumns.budgetItem)
          .eq('project_id', projectId)
          .isFilter('deleted_at', null),
      _ctx.client
          .from('project_trips')
          .select(ProjectsColumns.trip)
          .eq('project_id', projectId),
      _ctx.client
          .from('project_contractors')
          .select(
            'id, contact_id, linked_document_id, contract_amount, '
            'emergency_contacts(name, company_name)',
          )
          .eq('project_id', projectId),
      _ctx.client
          .from('project_documents')
          .select('link_type, contact_id, documents!inner(id)')
          .eq('project_id', projectId)
          .eq('link_type', 'contract')
          .isFilter('documents.deleted_at', null),
    ]);
    final items = ProjectsContext.rows(
      results[0],
    ).map(ProjectBudgetItem.fromJson).toList();
    final trips = ProjectsContext.rows(
      results[1],
    ).map(ProjectTrip.fromJson).toList();
    final contractors = ProjectsContext.rows(results[2]);
    // A receipt or contract whose document was deleted counts as missing.
    final referenced = <String>{
      for (final i in items) ?i.receiptDocumentId,
      for (final t in trips) ?t.receiptDocumentId,
      for (final c in contractors) ?(c['linked_document_id'] as String?),
    };
    final live = <String>{};
    if (referenced.isNotEmpty) {
      final docs = await _ctx.client
          .from('documents')
          .select('id')
          .inFilter('id', referenced.toList())
          .isFilter('deleted_at', null);
      live.addAll([
        for (final d in ProjectsContext.rows(docs)) d['id'] as String,
      ]);
    }
    final missing = ProjectBudgetService.missingReceipts(
      items,
      trips,
      liveDocumentIds: live,
    );
    missing.addAll(
      MissingContractsService.find(
        contractors: contractors,
        contractLinks: ProjectsContext.rows(results[3]),
        liveDocumentIds: live,
      ),
    );
    return missing;
  }
}
