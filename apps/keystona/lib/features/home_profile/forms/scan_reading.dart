import '../../../services/label_scanner_service.dart';

/// What a label scan gives the Add system form, as plain values: the fields
/// the form marks "from scan".
///
/// A field the scan was not sure of (low confidence) is still filled in, but
/// is listed in [check] instead of wearing the "from scan" edge: the form asks
/// the person to look at it.
class ScanFields {
  const ScanFields({
    this.brand,
    this.model,
    this.serial,
    this.month,
    this.year,
    this.fuel,
    this.output,
    this.filter,
    this.check = const <ScanCheck>{},
  });

  /// Reads a scan result. The install date is the label's manufacture date
  /// (or the estimated year): not a true install date, but the closest the
  /// label offers.
  factory ScanFields.fromResult(LabelScanResult r) {
    final parts = (r.manufactureDate ?? '').split('-');
    final year = int.tryParse(parts.first) ?? r.estimatedYear;
    final month = parts.length > 1 ? int.tryParse(parts[1]) : null;
    final c = r.confidence;
    return ScanFields(
      brand: _clean(r.brand),
      model: _clean(r.modelNumber),
      serial: _clean(r.serialNumber),
      month: month != null && month >= 1 && month <= 12 ? month : null,
      year: year,
      fuel: _clean(r.fuelType),
      output: _clean(r.outputLabel),
      filter: _clean(r.filterSize),
      check: {
        if (c.brandLow) ScanCheck.brand,
        if (c.modelLow) ScanCheck.model,
        if (c.serialLow) ScanCheck.serial,
        if (c.dateLow) ScanCheck.date,
      },
    );
  }

  static const ScanFields none = ScanFields();

  final String? brand;
  final String? model;
  final String? serial;
  final int? month;
  final int? year;

  /// Specifications read from the label (`systems.specifications`).
  final String? fuel;
  final String? output;
  final String? filter;

  /// Fields the scan read with low confidence.
  final Set<ScanCheck> check;

  /// Whether the scan read any of fuel, output or filter size.
  bool get hasSpecs => fuel != null || output != null || filter != null;

  /// How many fields the scan filled in ("We read 5 fields from the label").
  int get count => [
    brand,
    model,
    serial,
    month,
    year,
    fuel,
    output,
    filter,
  ].where((v) => v != null).length;

  static String? _clean(String? v) {
    final t = v?.trim();
    return t == null || t.isEmpty ? null : t;
  }
}

/// A scanned field that asks to be checked.
enum ScanCheck { brand, model, serial, date }
