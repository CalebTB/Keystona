import 'package:freezed_annotation/freezed_annotation.dart';

part 'breaker_entry.freezed.dart';
part 'breaker_entry.g.dart';

/// One breaker in `utility_shutoffs.circuit_directory`.
@freezed
abstract class BreakerEntry with _$BreakerEntry {
  const factory BreakerEntry({
    /// Breaker number as printed on the panel ("1", "14/16").
    required String number,
    @Default('') String label,
    int? amps,

    /// Kitchen, Heat & AC, Water, Laundry, Baths, Rooms, Garage, Outside.
    String? area,
  }) = _BreakerEntry;

  factory BreakerEntry.fromJson(Map<String, dynamic> json) =>
      _$BreakerEntryFromJson(json);
}

/// Area choices for [BreakerEntry.area], in kit order.
abstract final class BreakerAreas {
  static const all = [
    'Kitchen',
    'Heat & AC',
    'Water',
    'Laundry',
    'Baths',
    'Rooms',
    'Garage',
    'Outside',
  ];
}
