import '../models/utility_shutoff.dart';
import 'shutoff_values.dart';

/// A run of a HOW step; [bold] marks the part the kit emphasizes.
class StepSpan {
  const StepSpan(this.text, {this.bold = false});

  final String text;
  final bool bold;
}

/// The HOW steps of a shutoff: the saved ones, or defaults built from the
/// valve, turn direction and tools. Default wording is the kit's.
///
/// Steps mark bold runs with `**double asterisks**`.
abstract final class ShutoffSteps {
  static const _marker = '**';

  static List<String> forShutoff(UtilityShutoff shutoff) {
    final saved = shutoff.steps.where((s) => s.trim().isNotEmpty).toList();
    if (saved.isNotEmpty) return saved;
    return shutoff.utilityType == 'electrical'
        ? _electrical(shutoff)
        : _valve(shutoff);
  }

  static List<String> _electrical(UtilityShutoff s) {
    final amps = s.mainBreakerAmperage;
    return [
      'Open the panel door.',
      amps == null
          ? 'Find the big breaker at the top, marked **MAIN**.'
          : 'Find the big breaker at the top marked **MAIN $amps**.',
      'Push it firmly to **OFF**. The whole house goes dark.',
    ];
  }

  static List<String> _valve(UtilityShutoff s) {
    final tools = s.toolsRequired.where((t) => t.trim().isNotEmpty).toList();
    final valve = ShutoffValues.valveLabel(s.valveType)?.toLowerCase();
    final turn = ShutoffValues.turnLabel(s.turnDirection)?.toLowerCase();
    return [
      if (tools.isNotEmpty) 'Grab ${tools.join(', ')}.',
      'Find the ${valve ?? 'valve'}.',
      if (turn != null)
        ShutoffValues.isQuarterTurn(s.valveType)
            ? 'Turn it $_marker'
                'a quarter turn $turn$_marker, until it sits crosswise to the '
                'pipe.'
            : 'Turn it $_marker$turn$_marker until it stops.',
    ];
  }

  /// Splits [step] into plain and bold runs.
  static List<StepSpan> spans(String step) {
    final parts = step.split(_marker);
    return [
      for (var i = 0; i < parts.length; i++)
        if (parts[i].isNotEmpty) StepSpan(parts[i], bold: i.isOdd),
    ];
  }
}
