import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../services/supabase_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../repositories/project_steps_repository.dart';
import '../repositories/projects_supabase_context.dart';
import '../repositories/supabase_project_steps_repository.dart';

part 'project_steps_repository_provider.g.dart';

/// Data source behind the project_steps providers. Tests override it with the
/// fake in test/support/fake_projects_repositories.dart. Rebuilt when the
/// signed-in user changes.
@riverpod
ProjectStepsRepository projectStepsRepository(Ref ref) {
  ref.watch(authStateProvider.select((s) => s.value?.session?.user.id));
  return SupabaseProjectStepsRepository(ProjectsContext(SupabaseService.client));
}
