import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../services/supabase_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/home_report.dart';
import '../repositories/report_repository.dart';
import '../repositories/supabase_report_repository.dart';

part 'report_providers.g.dart';

/// Data source behind the report screens. Tests override it with
/// `FakeReportRepository`. Rebuilt when the signed-in user changes.
@riverpod
ReportRepository reportRepository(Ref ref) {
  ref.watch(authStateProvider.select((s) => s.value?.session?.user.id));
  return SupabaseReportRepository(SupabaseService.client);
}

/// The property's active home report (null when none). Invalidate after a
/// publish, an update or a turn-off.
@riverpod
Future<HomeReport?> activeHomeReport(Ref ref, String propertyId) =>
    ref.watch(reportRepositoryProvider).activeForProperty(propertyId);

/// The project's active one-project link (null when none).
@riverpod
Future<HomeReport?> activeProjectReport(Ref ref, String projectId) =>
    ref.watch(reportRepositoryProvider).activeForProject(projectId);
