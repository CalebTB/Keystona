import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../services/supabase_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../repositories/home_repository.dart';
import '../repositories/supabase_home_repository.dart';

part 'home_repository_provider.g.dart';

/// Data source behind the Home providers. Tests override it with
/// `FakeHomeRepository`. Rebuilt when the signed-in user changes.
@riverpod
HomeRepository homeRepository(Ref ref) {
  ref.watch(authStateProvider.select((s) => s.value?.session?.user.id));
  return SupabaseHomeRepository(SupabaseService.client);
}
