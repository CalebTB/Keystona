import '../models/account_summary.dart';
import '../models/data_export_request.dart';

/// Account data access for Settings. Screens and providers depend on this
/// interface only; tests override it with `FakeAccountRepository`.
///
/// Every method throws on failure (the UI catches and shows a snackbar).
abstract interface class AccountRepository {
  /// Counts and plan facts for the signed-in user (`get_account_summary`).
  Future<AccountSummary> summary();

  /// Writes `profiles.display_name` (trimmed; the caller validates).
  Future<void> updateName(String name);

  /// Checks [currentPassword], then sets [newPassword]. Throws
  /// [WrongCurrentPasswordException] when the current one is wrong.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Schedules deletion in 30 days and returns the purge date. A repeat call
  /// keeps the original date. The caller then signs out everywhere.
  Future<DateTime> requestDeletion();

  /// Restores an account in its deletion window. False when nothing was
  /// pending.
  Future<bool> cancelDeletion();

  /// Asks for a data export. Throws [ExportAlreadyOpenException] or
  /// [ExportRateLimitedException].
  Future<DataExportRequest> requestExport(ExportKind kind);

  /// The newest export request, or null when there is none.
  Future<DataExportRequest?> latestExport();

  /// Signs out of this device, or every device when [everywhere].
  Future<void> signOut({bool everywhere = false});

  /// Signs out every device except this one.
  Future<void> signOutOtherDevices();
}
