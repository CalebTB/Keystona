import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/emergency_contact.dart';
import '../models/shutoff_detail.dart';
import 'emergency_hub_provider.dart';
import 'emergency_repository_provider.dart';

part 'shutoff_detail_provider.g.dart';

/// One shutoff with its locals and photos; null when it is not set up.
@riverpod
Future<ShutoffDetail?> shutoffDetail(Ref ref, String utilityType) =>
    ref.watch(emergencyRepositoryProvider).fetchShutoffDetail(utilityType);

/// Contacts for the call cards on a shutoff screen. A failure reads as "no
/// contacts": the cards are secondary and must not block the page.
@riverpod
Future<List<EmergencyContact>> shutoffContacts(Ref ref) async {
  try {
    return await ref.watch(emergencyRepositoryProvider).fetchContacts();
  } catch (_) {
    return const [];
  }
}

/// When the Hub data was last pulled from the server; null before any sync.
@riverpod
Future<DateTime?> hubLastSynced(Ref ref) async {
  ref.watch(emergencyHubProvider);
  try {
    return await ref.watch(emergencyRepositoryProvider).lastSyncedAt();
  } catch (_) {
    return null;
  }
}
