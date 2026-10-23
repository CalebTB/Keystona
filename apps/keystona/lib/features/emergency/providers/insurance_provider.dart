import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../home_profile/providers/systems_provider.dart';
import '../models/insurance_policy.dart';
import '../services/insurance_summary.dart';
import 'emergency_hub_provider.dart';
import 'emergency_repository_provider.dart';

part 'insurance_provider.g.dart';

/// The street line for the list eyebrow; null when unknown or offline.
@riverpod
Future<String?> insuranceAddress(Ref ref) async {
  try {
    final brief = await ref.watch(propertyBriefProvider.future);
    return brief?.addressLine1;
  } catch (_) {
    return null;
  }
}

/// Active policies of the property in kit order. Writes update the local list
/// first (never `AsyncLoading`) and roll back when the write fails.
@riverpod
class InsurancePolicies extends _$InsurancePolicies {
  @override
  Future<List<InsurancePolicy>> build() async => InsuranceSummary.sorted(
        await ref.watch(emergencyRepositoryProvider).fetchInsurance(),
      );

  /// Pull-to-refresh: refetch (the cached repository also re-syncs).
  Future<void> refresh() async {
    final repo = ref.read(emergencyRepositoryProvider);
    state = await AsyncValue.guard(
      () async => InsuranceSummary.sorted(await repo.fetchInsurance()),
    );
    ref.invalidate(emergencyHubProvider);
  }

  Future<InsurancePolicy> addPolicy(Map<String, dynamic> data) async {
    final repo = ref.read(emergencyRepositoryProvider);
    final saved = await repo.addInsurance(data);
    _replace((list) => [...list, saved]);
    ref.invalidate(emergencyHubProvider);
    return saved;
  }

  Future<InsurancePolicy> savePolicy(
    String id,
    Map<String, dynamic> data,
  ) async {
    final repo = ref.read(emergencyRepositoryProvider);
    final saved = await repo.updateInsurance(id, data);
    _replace((list) => [for (final p in list) p.id == id ? saved : p]);
    ref.invalidate(emergencyHubProvider);
    return saved;
  }

  /// Soft delete: the row leaves the list now and comes back on failure.
  Future<void> deletePolicy(String id) async {
    final repo = ref.read(emergencyRepositoryProvider);
    final before = state.value;
    _replace((list) => list.where((p) => p.id != id).toList());
    try {
      await repo.softDeleteInsurance(id);
    } catch (_) {
      if (before != null) state = AsyncData(before);
      rethrow;
    }
    ref.invalidate(emergencyHubProvider);
  }

  void _replace(List<InsurancePolicy> Function(List<InsurancePolicy>) change) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(InsuranceSummary.sorted(change(current)));
  }
}
