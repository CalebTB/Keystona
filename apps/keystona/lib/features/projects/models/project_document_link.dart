// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'project_document_link.freezed.dart';
part 'project_document_link.g.dart';

/// A row from the `project_documents` join table, denormalized with document info.
@freezed
abstract class ProjectDocumentLink with _$ProjectDocumentLink {
  const factory ProjectDocumentLink({
    required String id,
    required String projectId,
    required String documentId,
    required String linkType,
    required String linkedBy,
    required DateTime createdAt,
    String? contactId,
    // Denormalized — not in DB row, assembled by provider.
    @Default('') String documentName,
    String? documentTypeName,
    DateTime? documentCreatedAt,
  }) = _ProjectDocumentLink;

  factory ProjectDocumentLink.fromJson(Map<String, dynamic> json) =>
      _$ProjectDocumentLinkFromJson(json);
}

/// Link type values and display labels for the `project_doc_link_type` DB enum.
abstract final class DocumentLinkTypes {
  static const all = [
    (value: 'receipt', label: 'Receipt'),
    (value: 'permit', label: 'Permit'),
    (value: 'contract', label: 'Contract'),
    (value: 'invoice', label: 'Invoice'),
    (value: 'warranty', label: 'Warranty'),
    (value: 'general', label: 'General'),
  ];

  static String labelFor(String value) => all
      .firstWhere((t) => t.value == value,
          orElse: () => (value: value, label: value))
      .label;

  /// Best link type for a document type name ("Receipt" -> receipt).
  static String guess(String? documentTypeName) {
    final n = (documentTypeName ?? '').toLowerCase();
    if (n.contains('receipt')) return 'receipt';
    if (n.contains('permit')) return 'permit';
    if (n.contains('contract')) return 'contract';
    if (n.contains('invoice')) return 'invoice';
    if (n.contains('warrant')) return 'warranty';
    return 'general';
  }
}

/// A property document offered by the Link documents sheet.
class ProjectDocumentCandidate {
  const ProjectDocumentCandidate({
    required this.id,
    required this.name,
    this.typeName,
    this.createdAt,
    this.linkedAs,
  });

  final String id;
  final String name;
  final String? typeName;
  final DateTime? createdAt;

  /// The link type when it is ALREADY on this project (locked in the sheet).
  final String? linkedAs;

  bool get alreadyLinked => linkedAs != null;

  /// Link type to use when the user picks it.
  String get suggestedLinkType => DocumentLinkTypes.guess(typeName);
}

/// A purchase or contractor without its paperwork (the Missing card).
class MissingPaperwork {
  const MissingPaperwork({
    required this.kind,
    required this.title,
    this.detail,
    this.itemId,
    this.tripId,
    this.projectContractorId,
    this.amount,
    this.date,
  });

  /// 'receipt' | 'contract'.
  final String kind;
  final String title;
  final String? detail;
  final String? itemId;
  final String? tripId;
  final String? projectContractorId;
  final double? amount;
  final DateTime? date;
}
