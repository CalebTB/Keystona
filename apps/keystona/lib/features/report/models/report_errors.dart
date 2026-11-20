/// Typed failures of the report RPCs. Mapped from SQLSTATE in
/// `ReportErrors.map`; the UI catches these and shows a snackbar.
sealed class ReportException implements Exception {
  const ReportException();
}

/// Publishing and refreshing need Premium (KL301).
class ReportPremiumRequiredException extends ReportException {
  const ReportPremiumRequiredException();
}

/// The PDF was built from an older snapshot than the stored one (KL302):
/// rebuild and try again.
class ReportStaleSnapshotException extends ReportException {
  const ReportStaleSnapshotException();
}

/// A link or QR can never carry the Emergency section (KL303).
class ReportEmergencyNotLinkableException extends ReportException {
  const ReportEmergencyNotLinkableException();
}

/// The property, project or report is not the caller's, or is gone (P0002).
class ReportNotFoundException extends ReportException {
  const ReportNotFoundException();
}

/// The server rejected a value (22023: invalid_config, invalid_mode,
/// invalid_expiry, invalid_closing_date, invalid_path, invalid_pdf).
class ReportInvalidException extends ReportException {
  const ReportInvalidException(this.reason);

  /// The server's message, e.g. `invalid_config`. Never shown to the user.
  final String reason;
}
