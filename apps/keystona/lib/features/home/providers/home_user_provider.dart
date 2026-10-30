import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/providers/auth_provider.dart';
import 'home_local_store.dart';

part 'home_user_provider.g.dart';

/// The signed-in user's id, null when signed out. Everything per-user on Home
/// watches this so it resets when the user changes.
@riverpod
String? homeUserId(Ref ref) =>
    ref.watch(authStateProvider.select((s) => s.value?.session?.user.id));

/// The signed-in user's offline stores (queue and snapshot cache), or null
/// when signed out. When the user changes the previous user's data is wiped.
@riverpod
Future<HomeLocalStore?> homeLocalStore(Ref ref) async {
  final userId = ref.watch(homeUserIdProvider);
  if (userId == null) return null;
  final prefs = await SharedPreferences.getInstance();
  return HomeLocalStore(prefs, userId);
}

/// Wipes the previous user's offline data on sign-out or user switch.
Future<void> clearHomeLocalData(String previousUserId) async {
  final prefs = await SharedPreferences.getInstance();
  await HomeLocalStore.clearFor(prefs, previousUserId);
}
