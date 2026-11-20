import 'dart:typed_data';

import '../models/emergency_contact.dart';
import '../models/emergency_hub_overview.dart';
import '../models/insurance_policy.dart';
import '../models/shutoff_detail.dart';
import '../models/shutoff_local.dart';
import '../models/shutoff_photo.dart';
import '../models/utility_shutoff.dart';

/// Thrown when the signed-in user has no property (the Hub shows its empty
/// state).
class NoEmergencyPropertyException implements Exception {
  const NoEmergencyPropertyException();
}

/// Thrown by [EmergencyRepository.deleteContact] when the contact is hired on
/// a project: the database refuses the delete (23503) so the project's
/// contract, rating and payments are not lost with it.
class ContactInUseException implements Exception {
  const ContactInUseException();
}

/// Data access for the Emergency feature. Screens and providers depend on this
/// interface only; tests override it with `FakeEmergencyRepository`, and the
/// offline layer wraps it.
///
/// All methods throw on failure (the UI catches and shows a snackbar).
/// `utilityType` is always 'water', 'gas' or 'electrical'. Maps passed to
/// add/update/save use snake_case column names; `user_id` and `property_id`
/// are added by the implementation.
abstract interface class EmergencyRepository {
  // ── Hub ───────────────────────────────────────────────────────────────────

  /// Shutoffs, local counts, pinned contacts (max 3), contact count, policies.
  /// Throws [NoEmergencyPropertyException] without a property.
  Future<EmergencyHubOverview> fetchHub();

  /// When the data was last pulled from the server. The online implementation
  /// returns the time of its last successful fetch (null before any).
  Future<DateTime?> lastSyncedAt();

  // ── Shutoffs ──────────────────────────────────────────────────────────────

  /// All shutoffs of the property (0-3 rows).
  Future<List<UtilityShutoff>> fetchShutoffs();

  /// The main shutoff of [utilityType] with its locals, photos and signed
  /// photo URLs; null when not set up yet.
  Future<ShutoffDetail?> fetchShutoffDetail(String utilityType);

  /// Creates or updates the shutoff in [data] (`utility_type` required).
  Future<UtilityShutoff> saveShutoff(Map<String, dynamic> data);

  /// Marks the shutoff ready (`is_complete = true`, `last_verified_at = now`).
  Future<UtilityShutoff> markReady(String shutoffId);

  // ── Local shutoffs ────────────────────────────────────────────────────────

  Future<ShutoffLocal> addLocalShutoff({
    required String shutoffId,
    required String label,
    required String locationDescription,
    String? handleType,
    String? turnDirection,
    String? notes,
  });

  Future<ShutoffLocal> updateLocalShutoff(
    String localId,
    Map<String, dynamic> data,
  );

  /// Deletes the local shutoff; its photo rows cascade. Storage files are
  /// removed by the implementation.
  Future<void> deleteLocalShutoff(String localId);

  // ── Photos ────────────────────────────────────────────────────────────────

  /// Uploads [bytes] to the private `emergency-photos` bucket and inserts the
  /// `shutoff_photos` row. [localId] null = photo of the main shutoff.
  /// [photoType] is a `ShutoffPhotoTypes` value.
  Future<ShutoffPhoto> addPhoto({
    required String shutoffId,
    String? localId,
    required String photoType,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
    String? caption,
  });

  /// Deletes the row and the stored file.
  Future<void> removePhoto(String photoId);

  /// Signed URLs (about one hour) for [photos], keyed by photo id.
  Future<Map<String, String>> signPhotoUrls(List<ShutoffPhoto> photos);

  // ── Contacts ──────────────────────────────────────────────────────────────

  /// All contacts: pinned first, then category, then name.
  Future<List<EmergencyContact>> fetchContacts();

  Future<EmergencyContact?> getContact(String contactId);

  Future<EmergencyContact> addContact(Map<String, dynamic> data);

  Future<EmergencyContact> updateContact(
    String contactId,
    Map<String, dynamic> data,
  );

  /// Hard delete (emergency_contacts has no deleted_at).
  Future<void> deleteContact(String contactId);

  /// Pins or unpins ([isFavorite]) a contact.
  Future<EmergencyContact> setFavorite(String contactId, bool isFavorite);

  /// Contacts for pickers (Projects contractors, Tasks): pinned first, then
  /// name.
  Future<List<EmergencyContact>> getContactsForPicker();

  // ── Insurance ─────────────────────────────────────────────────────────────

  /// Active (not soft-deleted) policies.
  Future<List<InsurancePolicy>> fetchInsurance();

  Future<InsurancePolicy> addInsurance(Map<String, dynamic> data);

  Future<InsurancePolicy> updateInsurance(
    String policyId,
    Map<String, dynamic> data,
  );

  Future<void> softDeleteInsurance(String policyId);

  /// Undo for [softDeleteInsurance].
  Future<void> restoreInsurance(String policyId);
}
