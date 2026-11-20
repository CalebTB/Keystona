import '../models/report_errors.dart';

/// Maps a Postgres error (SQLSTATE and message) to a [ReportException].
abstract final class ReportErrors {
  /// Returns null when the error is not one the report RPCs raise on purpose.
  static ReportException? map(String? code, String? message) {
    switch (code) {
      case 'KL301':
        return const ReportPremiumRequiredException();
      case 'KL302':
        return const ReportStaleSnapshotException();
      case 'KL303':
        return const ReportEmergencyNotLinkableException();
      case 'P0002':
        return const ReportNotFoundException();
      case '22023':
        return ReportInvalidException(message ?? 'invalid');
    }
    return null;
  }
}
