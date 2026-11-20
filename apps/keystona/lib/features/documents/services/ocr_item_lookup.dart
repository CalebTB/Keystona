import 'package:supabase_flutter/supabase_flutter.dart';

import '../repositories/current_property.dart';

/// A system or appliance a document could belong to.
class OcrItem {
  const OcrItem({
    required this.id,
    required this.isAppliance,
    required this.name,
    this.brand,
    this.model,
    this.serial,
  });

  final String id;
  final bool isAppliance;
  final String name;
  final String? brand;
  final String? model;
  final String? serial;
}

/// The live systems and appliances of the current property.
abstract interface class OcrItemLookup {
  Future<List<OcrItem>> items();
}

class SupabaseOcrItemLookup implements OcrItemLookup {
  const SupabaseOcrItemLookup(this._client);

  final SupabaseClient _client;

  static const String _columns = 'id, name, brand, model, serial_number';

  @override
  Future<List<OcrItem>> items() async {
    final propertyId = await currentPropertyId(_client);
    if (propertyId == null) return const [];
    final results = await Future.wait([
      _rows('systems', propertyId),
      _rows('appliances', propertyId),
    ]);
    return [
      for (final row in results[0]) _item(row, isAppliance: false),
      for (final row in results[1]) _item(row, isAppliance: true),
    ];
  }

  Future<List<Map<String, dynamic>>> _rows(String table, String propertyId) =>
      _client
          .from(table)
          .select(_columns)
          .eq('property_id', propertyId)
          .isFilter('deleted_at', null);

  static OcrItem _item(Map<String, dynamic> row, {required bool isAppliance}) =>
      OcrItem(
        id: row['id'] as String,
        isAppliance: isAppliance,
        name: (row['name'] as String?) ?? '',
        brand: row['brand'] as String?,
        model: row['model'] as String?,
        serial: row['serial_number'] as String?,
      );
}
