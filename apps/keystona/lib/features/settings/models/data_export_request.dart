/// What an export contains. Wire values match `data_export_requests.kind`.
enum ExportKind {
  full('full'),
  documents('documents');

  const ExportKind(this.wire);
  final String wire;
}

/// `data_export_requests.status`.
enum ExportStatus {
  requested,
  processing,
  ready,
  sent,
  failed;

  static ExportStatus parse(String? value) => ExportStatus.values.firstWhere(
    (s) => s.name == value,
    orElse: () => ExportStatus.requested,
  );

  /// Still being prepared (the server allows one open export at a time).
  bool get isOpen => this == requested || this == processing;
}

/// One export request as the Export screen needs it.
class DataExportRequest {
  const DataExportRequest({
    required this.id,
    required this.status,
    required this.kind,
    required this.requestedAt,
  });

  final String id;
  final ExportStatus status;
  final ExportKind kind;
  final DateTime requestedAt;

  factory DataExportRequest.fromJson(Map<String, dynamic> json) =>
      DataExportRequest(
        id: json['id'] as String,
        status: ExportStatus.parse(json['status'] as String?),
        kind: ExportKind.values.firstWhere(
          (k) => k.wire == json['kind'],
          orElse: () => ExportKind.full,
        ),
        requestedAt: DateTime.parse(json['requested_at'] as String),
      );
}

/// An export is already being prepared (SQLSTATE KL201).
class ExportAlreadyOpenException implements Exception {
  const ExportAlreadyOpenException();
}

/// One export per 24 hours (SQLSTATE KL202).
class ExportRateLimitedException implements Exception {
  const ExportRateLimitedException();
}

/// The password the user typed as "current" is wrong.
class WrongCurrentPasswordException implements Exception {
  const WrongCurrentPasswordException();
}
