import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../services/supabase_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home_profile/providers/home_profile_provider.dart';
import '../settings_copy.dart';
import 'account_repository_provider.dart';

part 'settings_identity_provider.g.dart';

/// Who is signed in, as plain values (tests override this provider).
class ProfileIdentity {
  const ProfileIdentity({
    required this.name,
    required this.email,
    required this.usesPassword,
  });

  final String name;
  final String email;

  /// Signed in with email and password (not Apple or Google).
  final bool usesPassword;
}

@riverpod
ProfileIdentity profileIdentity(Ref ref) {
  ref.watch(authStateProvider.select((s) => s.value?.session?.user.id));
  final user = SupabaseService.client.auth.currentUser;
  final email = user?.email ?? '';
  final meta = user?.userMetadata ?? const <String, dynamic>{};
  String clean(Object? v) => (v as String? ?? '').trim();
  var name = clean(meta['display_name']);
  if (name.isEmpty) name = clean(meta['full_name']);
  if (name.isEmpty) {
    name = email.isNotEmpty
        ? email.split('@').first
        : SettingsHubCopy.youFallback;
  }
  final provider = user?.appMetadata['provider'];
  return ProfileIdentity(
    name: name,
    email: email,
    usesPassword: provider == null || provider == 'email',
  );
}

/// The display name shown on the Hub and Profile. Saving is optimistic: the
/// new name shows at once and rolls back, rethrowing, when the write fails.
@riverpod
class ProfileName extends _$ProfileName {
  @override
  String build() => ref.watch(profileIdentityProvider).name;

  Future<void> saveName(String name) async {
    final previous = state;
    final repository = ref.read(accountRepositoryProvider);
    state = name;
    try {
      await repository.updateName(name);
    } catch (_) {
      if (ref.mounted) state = previous;
      rethrow;
    }
  }
}

/// The street line of the user's home, or null until it loads.
@riverpod
String? hubAddress(Ref ref) => ref.watch(
  homeProfileProvider.select((v) => v.value?.property.addressLine1),
);

/// True while the home has neither loaded nor failed, so the Hub shows a
/// placeholder instead of the fallback "Home" label.
@riverpod
bool hubHomeLoading(Ref ref) {
  final home = ref.watch(homeProfileProvider);
  return !home.hasValue && !home.hasError;
}

/// `1.0 (42)`, or null when the platform cannot say.
@riverpod
Future<String?> appVersion(Ref ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    return '${info.version} (${info.buildNumber})';
  } catch (_) {
    return null;
  }
}
