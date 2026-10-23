import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/emergency_contact.dart';
import 'emergency_hub_provider.dart';
import 'emergency_repository_provider.dart';

part 'contacts_list_provider.g.dart';

/// All contacts of the property (pinned first), with optimistic mutations.
///
/// Writes go through the repository; the hub overview is invalidated after
/// each so its pinned list and count stay right. A failed write rolls the
/// list back and rethrows so the caller can show a snackbar.
@riverpod
class ContactsList extends _$ContactsList {
  @override
  Future<List<EmergencyContact>> build() =>
      ref.read(emergencyRepositoryProvider).fetchContacts();

  /// Pull-to-refresh and retry. Keeps the old list on screen while loading.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  /// Creates a contact and returns it.
  Future<EmergencyContact> addContact(Map<String, dynamic> data) async {
    final created = await ref.read(emergencyRepositoryProvider).addContact(data);
    _set(_sorted([...?state.value, created]));
    _syncHub();
    return created;
  }

  /// Updates the fields in [data] on contact [id].
  Future<EmergencyContact> updateContact(
    String id,
    Map<String, dynamic> data,
  ) async {
    final before = state.value;
    final repo = ref.read(emergencyRepositoryProvider);
    try {
      final saved = await repo.updateContact(id, data);
      _set(_sorted([
        for (final c in state.value ?? const <EmergencyContact>[])
          if (c.id == id) saved else c,
      ]));
      _syncHub();
      return saved;
    } catch (_) {
      if (before != null) _set(before);
      rethrow;
    }
  }

  /// Pins or unpins, showing the change before the write finishes.
  Future<void> setFavorite(String id, bool isFavorite) async {
    final before = state.value;
    if (before == null) return;
    _set(_sorted([
      for (final c in before)
        if (c.id == id) c.copyWith(isFavorite: isFavorite) else c,
    ]));
    try {
      await ref.read(emergencyRepositoryProvider).setFavorite(id, isFavorite);
      _syncHub();
    } catch (_) {
      _set(before);
      rethrow;
    }
  }

  /// Removes the contact (hard delete; there is no Undo).
  Future<void> deleteContact(String id) async {
    final before = state.value;
    if (before != null) _set(before.where((c) => c.id != id).toList());
    try {
      await ref.read(emergencyRepositoryProvider).deleteContact(id);
      _syncHub();
    } catch (_) {
      if (before != null) _set(before);
      rethrow;
    }
  }

  /// Counts a call for smart sorting. Never blocks or fails the call.
  Future<void> recordCall(EmergencyContact contact) async {
    try {
      await ref
          .read(emergencyRepositoryProvider)
          .updateContact(contact.id, {'times_used': contact.timesUsed + 1});
    } catch (_) {
      // note: secondary write; the call itself already happened.
    }
  }

  void _set(List<EmergencyContact> list) => state = AsyncData(list);

  void _syncHub() => ref.invalidate(emergencyHubProvider);

  /// Pinned first, then category, then title (the repository's order).
  List<EmergencyContact> _sorted(List<EmergencyContact> list) {
    final copy = List.of(list);
    copy.sort((a, b) {
      if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
      final byCategory = a.category.compareTo(b.category);
      return byCategory != 0 ? byCategory : a.name.compareTo(b.name);
    });
    return copy;
  }
}
