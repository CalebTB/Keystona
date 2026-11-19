import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

/// The free plan's caps, in one place. Copy that prints a number reads it from
/// here (the kit draws 50 documents; Caleb decided 25, 2026-11-18).
abstract final class FreeLimits {
  static const int documents = 25;

  /// 2 projects TOTAL, whatever their status; deleting one frees the slot.
  static const int projects = 2;
  static const int contacts = 10;

  /// Contacts pinned to the Emergency page.
  static const int pins = 3;

  /// Photos per system or appliance (client-enforced only).
  static const int itemPhotos = 4;

  /// Usage at or above this share of the limit turns amber.
  static const double warnShare = 0.8;

  /// Postgres SQLSTATE the free-limit triggers raise.
  static const String sqlState = 'KL001';

  /// Message prefix of that error: `free_limit_reached:<table>`.
  static const String messagePrefix = 'free_limit_reached:';

  /// Maps the server's KL001 error to the typed exception the UI already
  /// handles (so the UpgradeSheet shows). Returns null for any other error.
  static Exception? fromServerError(Object error) {
    if (error is! PostgrestException) return null;
    final message = error.message;
    final isLimit =
        error.code == sqlState || message.startsWith(messagePrefix);
    if (!isLimit) return null;
    final resource = message.startsWith(messagePrefix)
        ? message.substring(messagePrefix.length).trim()
        : '';
    final limit = int.tryParse((error.details ?? '').toString().trim());
    return switch (resource) {
      'documents' => const DocumentLimitException(),
      'projects' => ProjectLimitReachedException(limit ?? projects),
      'emergency_contacts' => ContactLimitReachedException(limit ?? contacts),
      _ => null,
    };
  }

  /// Runs [action]; a KL001 error becomes its typed limit exception.
  static Future<T> mapServerLimit<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      final mapped = fromServerError(error);
      if (mapped != null) throw mapped;
      rethrow;
    }
  }
}

/// A free user tried to add a document past [FreeLimits.documents].
class DocumentLimitException implements Exception {
  const DocumentLimitException();
}

/// Older name for the project cap error; new code throws
/// [ProjectLimitReachedException].
class ProjectLimitException implements Exception {
  const ProjectLimitException();
}

/// A free user tried to create a project past [FreeLimits.projects].
class ProjectLimitReachedException implements Exception {
  const ProjectLimitReachedException(this.limit);
  final int limit;

  @override
  String toString() => 'ProjectLimitReachedException(limit: $limit)';
}

/// A free user tried to add a contact past [FreeLimits.contacts].
class ContactLimitReachedException implements Exception {
  const ContactLimitReachedException(this.limit);
  final int limit;

  @override
  String toString() => 'ContactLimitReachedException(limit: $limit)';
}
