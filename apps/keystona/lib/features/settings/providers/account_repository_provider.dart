import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../services/supabase_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/account_summary.dart';
import '../repositories/account_repository.dart';
import '../repositories/supabase_account_repository.dart';

part 'account_repository_provider.g.dart';

/// Data source behind the Settings providers. Tests override it with
/// `FakeAccountRepository`. Rebuilt when the signed-in user changes.
@riverpod
AccountRepository accountRepository(Ref ref) {
  ref.watch(authStateProvider.select((s) => s.value?.session?.user.id));
  return SupabaseAccountRepository(SupabaseService.client);
}

/// The signed-in user's counts and plan facts. Invalidate after a write that
/// changes a count (document, project or contact added or removed).
@riverpod
Future<AccountSummary> accountSummary(Ref ref) =>
    ref.watch(accountRepositoryProvider).summary();
