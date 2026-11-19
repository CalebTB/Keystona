import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../services/supabase_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/data_export_request.dart';
import '../services/tasks_csv_export.dart';
import 'account_repository_provider.dart';

part 'export_providers.g.dart';

/// Rows for the Premium tasks CSV. Tests override it with a fake.
@riverpod
TasksCsvSource tasksCsvSource(Ref ref) {
  ref.watch(authStateProvider.select((s) => s.value?.session?.user.id));
  return SupabaseTasksCsvSource(SupabaseService.client);
}

/// Opens the share sheet for the CSV. Tests override it with a fake.
@riverpod
TasksCsvSharer tasksCsvSharer(Ref ref) => const SharePlusTasksCsvSharer();

/// What a request to the server came to.
enum ExportOutcome { requested, alreadyOpen, rateLimited, failed }

/// The newest export request, and the action that asks for another.
@riverpod
class ExportRequests extends _$ExportRequests {
  @override
  Future<DataExportRequest?> build() =>
      ref.watch(accountRepositoryProvider).latestExport();

  /// Asks for an export of [kind]. Never sets the state to loading; the
  /// screen shows its own busy flag.
  Future<ExportOutcome> request(ExportKind kind) async {
    final repository = ref.read(accountRepositoryProvider);
    try {
      final made = await repository.requestExport(kind);
      if (ref.mounted) state = AsyncData(made);
      return ExportOutcome.requested;
    } on ExportAlreadyOpenException {
      if (ref.mounted) ref.invalidateSelf();
      return ExportOutcome.alreadyOpen;
    } on ExportRateLimitedException {
      if (ref.mounted) ref.invalidateSelf();
      return ExportOutcome.rateLimited;
    } catch (_) {
      return ExportOutcome.failed;
    }
  }
}
