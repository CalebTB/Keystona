import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/aurora_motion.dart';
import '../models/onboarding_models.dart';
import 'address_parser.dart';
import 'onboarding_services.dart';

/// Address search through Apple Maps on iOS (`MKLocalSearchCompleter`, then
/// `MKLocalSearch` for the picked one). Free, no API key. Native side:
/// `ios/Runner/AppDelegate.swift`, channel `keystona/address`.
///
/// Suggestions arrive as two lines without a ZIP, so a pick makes one more
/// call to resolve the street, city, state and ZIP. When Apple Maps finds
/// nothing, the typed "street, city, ST 12345" fallback still works.
class AppleMapsAddressSource implements AddressSource {
  const AppleMapsAddressSource();

  static const MethodChannel channel = MethodChannel('keystona/address');

  @override
  Future<List<OnbAddress>> suggest(String text) async {
    final query = text.trim();
    if (query.length < AddressParser.minChars) return const [];
    final List<Object?>? rows;
    try {
      rows = await channel
          .invokeListMethod<Object?>('suggest', {'query': query})
          .timeout(AuroraMotion.addressLookupTimeout);
    } on Object catch (e) {
      // Search unavailable (no connection, throttled, or a build without the
      // native side): fall back to the typed format instead of an error.
      // Logs the error kind only, never the address.
      if (kDebugMode) debugPrint('Address search unavailable: ${_kind(e)}');
      return AddressParser.suggest(text);
    }
    final found = [
      for (final row in rows ?? const <Object?>[])
        if (row is Map && (row['title'] as String? ?? '').isNotEmpty)
          OnbAddress(
            street: row['title'] as String,
            city: '',
            state: '',
            zip: '',
            detail: row['subtitle'] as String?,
          ),
    ];
    return found.isNotEmpty ? found : AddressParser.suggest(text);
  }

  static String _kind(Object e) => switch (e) {
    PlatformException(:final code) => code,
    MissingPluginException() => 'missing native side (rebuild the app)',
    TimeoutException() => 'timeout',
    _ => e.runtimeType.toString(),
  };

  @override
  Future<OnbAddress?> resolve(OnbAddress suggestion) async {
    // Already complete (the typed fallback): nothing to look up.
    if (suggestion.detail == null) return suggestion;
    final row = await channel
        .invokeMapMethod<String, Object?>('resolve', {
          'title': suggestion.street,
          'subtitle': suggestion.detail,
        })
        .timeout(AuroraMotion.addressLookupTimeout);
    if (row == null) return null;
    final street = (row['street'] as String? ?? '').trim();
    final city = (row['city'] as String? ?? '').trim();
    final state = (row['state'] as String? ?? '').trim().toUpperCase();
    final zip = (row['zip'] as String? ?? '').trim();
    // Homes are US addresses: a ZIP and a two-letter state are required.
    if (street.isEmpty || city.isEmpty || state.length != 2 || zip.isEmpty) {
      return null;
    }
    return OnbAddress(
      street: street,
      city: city,
      state: state,
      zip: zip.length > 5 ? zip.substring(0, 5) : zip,
    );
  }
}
