import '../models/insurance_policy.dart';

/// Declarations-page scan (Premium). No Edge Function exists yet.
abstract final class InsuranceScanService {
  /// Reads a declarations page and returns the fields it found as a
  /// [InsurancePolicy] column map (company, policy number, dates, amounts).
  ///
  /// [#N] stub; the screen shows "Scanning isn't available yet".
  static Future<Map<String, dynamic>> scanDeclarations() =>
      throw UnimplementedError('scanDeclarations() implemented by issue #N');
}
