import '../models/shutoff_local.dart';
import 'shutoff_values.dart';

/// The mono line under a local shutoff ("OVAL HANDLE · TURN CLOCKWISE").
abstract final class ShutoffLocalSummary {
  static String line(ShutoffLocal local) {
    final handle = ShutoffValues.handleLabel(local.handleType);
    final turn = ShutoffValues.turnLabel(local.turnDirection);
    return [?handle, if (turn != null) 'Turn $turn'].join(' · ').toUpperCase();
  }
}
