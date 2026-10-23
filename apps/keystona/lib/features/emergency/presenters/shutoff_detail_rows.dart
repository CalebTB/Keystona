import 'package:intl/intl.dart';

import '../models/utility_shutoff.dart';
import '../shutoff_copy.dart';
import 'shutoff_values.dart';

/// One label / value line of the DETAILS card.
class DetailRow {
  const DetailRow(this.label, this.value);

  final String label;
  final String value;
}

/// Rows of the DETAILS card for water and gas. Rows with no data are left out.
abstract final class ShutoffDetailRows {
  static List<DetailRow> build(UtilityShutoff s) {
    final valve = ShutoffValues.valveLabel(s.valveType);
    final turn = ShutoffValues.turnLabel(s.turnDirection);
    final tools = s.toolsRequired.where((t) => t.trim().isNotEmpty).toList();
    final checked = s.lastVerifiedAt;
    return [
      if (valve != null) DetailRow(ShutoffCopy.valve, valve),
      if (turn != null)
        DetailRow(
          ShutoffCopy.turn,
          ShutoffValues.isQuarterTurn(s.valveType)
              ? '$turn · ${ShutoffCopy.quarterTurn}'
              : turn,
        ),
      DetailRow(
        ShutoffCopy.tools,
        tools.isEmpty ? ShutoffCopy.toolsNone : tools.join(' · '),
      ),
      if (checked != null)
        DetailRow(
          s.utilityType == 'gas'
              ? ShutoffCopy.lastChecked
              : ShutoffCopy.lastTested,
          DateFormat.yMMMd().format(checked.toLocal()),
        ),
    ];
  }
}
