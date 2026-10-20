import '../models/home_item.dart';

/// Reads the systems and appliances of a property for the Home profile
/// overview and lifespan screens (only the columns they need).
abstract interface class HomeItemsRepository {
  /// Systems and appliances that are still in service, not soft-deleted.
  ///
  /// [yearBuilt] is the property's; systems with no install date read an
  /// estimated age from it. Appliances never do.
  Future<List<HomeItem>> fetchItems(String propertyId, {int? yearBuilt});
}
