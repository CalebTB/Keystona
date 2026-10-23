/// Stored values and display labels for shutoff fields. Legacy values
/// (`gate`, `butterfly`, `counter_clockwise`) stay readable.
abstract final class ShutoffValues {
  static const valveLever = 'lever';
  static const valveBall = 'ball';
  static const turnClockwise = 'clockwise';
  static const turnCounter = 'counter_clockwise';

  /// Valves a quarter turn closes. Others turn until they stop.
  static const _quarterTurn = {valveLever, valveBall};

  static bool isQuarterTurn(String? valve) => _quarterTurn.contains(valve);

  static String? valveLabel(String? valve) => switch (valve) {
        'lever' => 'Lever',
        'ball' => 'Ball valve',
        'gate' => 'Gate valve',
        'butterfly' => 'Butterfly valve',
        'other' => 'Other',
        _ => null,
      };

  static String? turnLabel(String? turn) => switch (turn) {
        'clockwise' => 'Clockwise',
        'counter_clockwise' => 'Counterclockwise',
        _ => null,
      };

  static String? handleLabel(String? handle) => switch (handle) {
        'oval' => 'Oval handle',
        'lever' => 'Lever',
        'wheel' => 'Wheel',
        _ => null,
      };
}
