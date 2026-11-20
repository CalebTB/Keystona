import '../models/report_errors.dart';
import '../report_copy.dart';

/// The words for a failed report action. Never shows the raw exception.
abstract final class ReportShareErrors {
  static String message(Object error) => switch (error) {
    ReportPremiumRequiredException() => ReportCopy.errorPremium,
    ReportStaleSnapshotException() => ReportCopy.errorStale,
    ReportEmergencyNotLinkableException() => ReportCopy.errorEmergencyLink,
    ReportNotFoundException() => ReportCopy.errorNotFound,
    ReportInvalidException() => ReportCopy.errorInvalid,
    _ => ReportCopy.errorGeneric,
  };
}
