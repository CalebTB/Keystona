import '../models/utility_shutoff.dart';
import 'shutoff_values.dart';

/// The mono summary line under a shutoff on the Hub
/// ("BALL VALVE · TURN CLOCKWISE · +3 LOCAL").
abstract final class ShutoffSummary {
  static String line(UtilityShutoff shutoff, {int localCount = 0}) {
    final parts = shutoff.utilityType == 'electrical'
        ? _electrical(shutoff)
        : _valve(shutoff, localCount);
    return parts.join(' · ').toUpperCase();
  }

  static List<String> _valve(UtilityShutoff s, int localCount) => [
        ?ShutoffValues.valveLabel(s.valveType),
        if (ShutoffValues.turnLabel(s.turnDirection) case final turn?)
          'Turn $turn',
        if (localCount > 0) '+$localCount local',
      ];

  static List<String> _electrical(UtilityShutoff s) {
    final location = s.mainBreakerLocation?.trim();
    return [
      if (s.mainBreakerAmperage != null) 'Main ${s.mainBreakerAmperage} A',
      if (location != null && location.isNotEmpty) location,
      if (s.circuitDirectory.isNotEmpty)
        '${s.circuitDirectory.length} breakers',
    ];
  }
}
