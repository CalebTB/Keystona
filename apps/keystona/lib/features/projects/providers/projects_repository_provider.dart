import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../services/providers/service_providers.dart';
import '../../../services/supabase_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../repositories/projects_repository.dart';
import '../repositories/projects_supabase_context.dart';
import '../repositories/supabase_projects_repository.dart';

part 'projects_repository_provider.g.dart';

/// Data source behind the Projects list and detail. Tests override it with
/// `FakeProjectsRepository`. Rebuilt when the signed-in user changes.
///
/// The free-plan limit (2 projects total) is enforced inside
/// `createProject`; the repository is rebuilt when the entitlement changes.
@riverpod
ProjectsRepository projectsRepository(Ref ref) {
  ref.watch(authStateProvider.select((s) => s.value?.session?.user.id));
  // Watched (not read at call time) so a disposed provider never reads a Ref.
  final isPremium = ref.watch(isPremiumProvider);
  return SupabaseProjectsRepository(
    ProjectsContext(SupabaseService.client),
    isPremium: () => isPremium,
  );
}
