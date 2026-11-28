import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../home/providers/home_provider.dart';
import '../models/emergency_contact.dart';
import '../models/emergency_hub_overview.dart';
import '../models/utility_shutoff.dart';
import 'emergency_repository_provider.dart';

export '../repositories/emergency_repository.dart'
    show NoEmergencyPropertyException;

part 'emergency_hub_provider.g.dart';

/// Loads the Emergency Hub overview and carries the mutations the legacy
/// screens call. All data access goes through [emergencyRepositoryProvider].
@riverpod
class EmergencyHubNotifier extends _$EmergencyHubNotifier {
  @override
  Future<EmergencyHubOverview> build() =>
      ref.watch(emergencyRepositoryProvider).fetchHub();

  /// Refetches after a write. A write that finishes after the hub was
  /// disposed has nothing to reload (Riverpod 3.4 throws on a disposed ref).
  Future<void> _reload() async {
    if (!ref.mounted) return;
    ref.invalidateSelf();
    await future;
  }

  /// Refetches (pull-to-refresh).
  Future<void> refresh() async {
    final repo = ref.read(emergencyRepositoryProvider);
    state = await AsyncValue.guard(repo.fetchHub);
  }

  /// The shutoff of [utilityType], or null when not set up yet.
  Future<UtilityShutoff?> getShutoff(String utilityType) async {
    final detail = await ref
        .read(emergencyRepositoryProvider)
        .fetchShutoffDetail(utilityType);
    return detail?.shutoff;
  }

  Future<void> saveShutoff(Map<String, dynamic> data) async {
    final container = ref.container;
    await ref.read(emergencyRepositoryProvider).saveShutoff(data);
    container.invalidate(homeProvider); // Home's setup guide counts shutoffs.
    await _reload();
  }

  /// Returns the new contact's ID.
  Future<String> addContact(Map<String, dynamic> data) async {
    final contact = await ref
        .read(emergencyRepositoryProvider)
        .addContact(data);
    await _reload();
    return contact.id;
  }

  Future<void> updateContact(String id, Map<String, dynamic> data) async {
    await ref.read(emergencyRepositoryProvider).updateContact(id, data);
    await _reload();
  }

  Future<void> deleteContact(String id) async {
    await ref.read(emergencyRepositoryProvider).deleteContact(id);
    await _reload();
  }

  /// Contacts for pickers (Projects contractors, Tasks). Pinned first, then
  /// name.
  Future<List<EmergencyContact>> getContactsForPicker() =>
      ref.read(emergencyRepositoryProvider).getContactsForPicker();

  Future<void> addInsurance(Map<String, dynamic> data) async {
    await ref.read(emergencyRepositoryProvider).addInsurance(data);
    await _reload();
  }

  Future<void> updateInsurance(String id, Map<String, dynamic> data) async {
    await ref.read(emergencyRepositoryProvider).updateInsurance(id, data);
    await _reload();
  }

  Future<void> deleteInsurance(String id) async {
    await ref.read(emergencyRepositoryProvider).softDeleteInsurance(id);
    await _reload();
  }
}
