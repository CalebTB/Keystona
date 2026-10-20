import 'dart:convert';

import 'package:image_picker/image_picker.dart';

import 'supabase_service.dart';

/// How sure the scan is of a value it read.
enum ScanConfidenceLevel {
  high,
  medium,
  low;

  static ScanConfidenceLevel? parse(Object? value) {
    if (value is! String) return null;
    return switch (value.trim().toLowerCase()) {
      'high' => high,
      'medium' => medium,
      'low' => low,
      _ => null,
    };
  }
}

/// Per-field confidence of the label read. A missing level (older function,
/// or a field that was not read) is null, and null never asks for a check.
class ScanConfidence {
  const ScanConfidence({
    this.brand,
    this.modelNumber,
    this.serialNumber,
    this.manufactureDate,
  });

  factory ScanConfidence.fromJson(Object? json) {
    if (json is! Map) return none;
    return ScanConfidence(
      brand: ScanConfidenceLevel.parse(json['brand']),
      modelNumber: ScanConfidenceLevel.parse(json['modelNumber']),
      serialNumber: ScanConfidenceLevel.parse(json['serialNumber']),
      manufactureDate: ScanConfidenceLevel.parse(json['manufactureDate']),
    );
  }

  static const ScanConfidence none = ScanConfidence();

  final ScanConfidenceLevel? brand;
  final ScanConfidenceLevel? modelNumber;
  final ScanConfidenceLevel? serialNumber;
  final ScanConfidenceLevel? manufactureDate;

  bool get brandLow => brand == ScanConfidenceLevel.low;
  bool get modelLow => modelNumber == ScanConfidenceLevel.low;
  bool get serialLow => serialNumber == ScanConfidenceLevel.low;
  bool get dateLow => manufactureDate == ScanConfidenceLevel.low;
}

/// Result returned by the scan-label Edge Function.
///
/// Reads both the original response and the structured one (label facts,
/// confidence). Every new field is optional: an older response gives nulls
/// and [labelFound] true, and a field of the wrong type is ignored.
class LabelScanResult {
  const LabelScanResult({
    this.labelFound = true,
    this.brand,
    this.modelNumber,
    this.serialNumber,
    this.name,
    this.manufactureDate,
    this.estimatedYear,
    this.category,
    this.estimatedLifespanYears,
    this.estimatedReplacementCostUsd,
    this.notes,
    this.confidence = ScanConfidence.none,
    this.fuelType,
    this.outputLabel,
    this.filterSize,
    this.applianceType,
    this.capacity,
    this.energyStar,
    this.specifications = const <String, String>{},
  });

  factory LabelScanResult.fromJson(Map<String, dynamic> json) {
    return LabelScanResult(
      labelFound: json['labelFound'] != false,
      brand: _text(json['brand']),
      modelNumber: _text(json['modelNumber']),
      serialNumber: _text(json['serialNumber']),
      name: _text(json['name']),
      manufactureDate: _text(json['manufactureDate']),
      estimatedYear: _int(json['estimatedYear']),
      category: _text(json['category']),
      estimatedLifespanYears: _int(json['estimatedLifespanYears']),
      estimatedReplacementCostUsd: _int(json['estimatedReplacementCostUsd']),
      notes: _text(json['notes']),
      confidence: ScanConfidence.fromJson(json['confidence']),
      fuelType: _text(json['fuelType']),
      outputLabel: _text(json['outputLabel']),
      filterSize: _text(json['filterSize']),
      applianceType: _text(json['applianceType']),
      capacity: _text(json['capacity']),
      energyStar: json['energyStar'] is bool
          ? json['energyStar'] as bool
          : null,
      specifications: _pairs(json['specifications']),
    );
  }

  static String? _text(Object? v) {
    if (v is! String) return null;
    final t = v.trim();
    return t.isEmpty ? null : t;
  }

  static int? _int(Object? v) => v is num ? v.toInt() : null;

  static Map<String, String> _pairs(Object? v) {
    if (v is! Map) return const <String, String>{};
    return {
      for (final e in v.entries)
        if (e.key is String && _text(e.value) != null)
          (e.key as String): _text(e.value)!,
    };
  }

  /// False when the photo shows no readable label. Responses from before the
  /// field existed read as true.
  final bool labelFound;
  final String? brand;
  final String? modelNumber;
  final String? serialNumber;
  final String? name;
  final String? manufactureDate;
  final int? estimatedYear;
  final String? category;
  final int? estimatedLifespanYears;
  final int? estimatedReplacementCostUsd;

  /// Key specs found on the label: capacity, voltage, BTU, SEER, Energy Star, etc.
  final String? notes;

  /// How sure the read is of brand, model, serial and manufacture date.
  final ScanConfidence confidence;

  /// Systems: "Natural gas", "Electric", ...
  final String? fuelType;

  /// Systems: "80,000 BTU", "3.5 tons", ...
  final String? outputLabel;

  /// Systems: "16x25x1".
  final String? filterSize;

  /// Appliances: "Front-load", "French door", ...
  final String? applianceType;

  /// Appliances: "4.5 cu ft".
  final String? capacity;

  /// Appliances: null when the label does not say.
  final bool? energyStar;

  /// Other label facts, label to value.
  final Map<String, String> specifications;

  /// Nothing usable was read: no label, or no field at all.
  bool get isEmpty =>
      !labelFound ||
      (brand == null &&
          modelNumber == null &&
          serialNumber == null &&
          name == null &&
          manufactureDate == null &&
          estimatedYear == null &&
          category == null &&
          fuelType == null &&
          outputLabel == null &&
          filterSize == null &&
          applianceType == null &&
          capacity == null &&
          energyStar != true);

  /// The "N details found" count: every field the scan filled in.
  int get fieldCount => [
    brand,
    modelNumber,
    serialNumber,
    name,
    category,
    estimatedLifespanYears?.toString(),
    manufactureDate ?? estimatedYear?.toString(),
    fuelType,
    outputLabel,
    filterSize,
    applianceType,
    capacity,
    if (energyStar == true) 'energy_star',
  ].where((v) => v != null && v.isNotEmpty).length;
}

/// Sends a label photo to the scan-label Edge Function and returns
/// the extracted appliance/system data.
abstract final class LabelScannerService {
  static Future<LabelScanResult> scanImage(
    XFile photo, {
    bool isAppliance = false,
  }) async {
    final session = SupabaseService.client.auth.currentSession;
    if (session == null) throw StateError('Not authenticated');

    final bytes = await photo.readAsBytes();
    final base64Image = base64Encode(bytes);

    final ext = photo.name.split('.').last.toLowerCase();
    final mimeType = switch (ext) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'heic' => 'image/heic',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };

    final response = await SupabaseService.client.functions.invoke(
      'scan-label',
      body: {
        'imageBase64': base64Image,
        'mimeType': mimeType,
        'formType': isAppliance ? 'appliance' : 'system',
      },
      headers: {'Authorization': 'Bearer ${session.accessToken}'},
    );

    if (response.data == null) {
      throw Exception('No response from scan-label function');
    }

    final data = response.data is Map
        ? response.data as Map<String, dynamic>
        : Map<String, dynamic>.from(response.data as Map);

    if (data.containsKey('error')) {
      throw Exception(data['error']);
    }

    return LabelScanResult.fromJson(data);
  }
}
