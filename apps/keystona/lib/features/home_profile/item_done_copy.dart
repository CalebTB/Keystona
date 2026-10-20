import 'models/item_service_entry.dart';

/// Copy for the Done tab's service-log rows (invented: the kit draws one
/// "UNDER WARRANTY" row and no kind labels).
abstract final class ItemDoneCopy {
  static String kind(ServiceKind kind) => switch (kind) {
    ServiceKind.installed => 'INSTALLED',
    ServiceKind.purchased => 'PURCHASED',
    ServiceKind.service => 'SERVICE',
    ServiceKind.repair => 'REPAIR',
  };

  /// Kit: "FEB 2025 · UNDER WARRANTY".
  static const String underWarranty = 'UNDER WARRANTY';

  /// One of the two sources failed; the other is shown.
  static const String partialTasks =
      "Couldn't load finished tasks. Totals are missing them.";
  static const String partialLog =
      "Couldn't load repairs and service. Totals are missing them.";
  static const String retry = 'Try again';

  static String openEntry(String title) => 'Edit: $title';
}
