import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_text_field.dart';
import '../../presenters/shutoff_values.dart';
import '../../shutoff_copy.dart';
import 'segmented_choice.dart';

/// The fields every shutoff has: WHERE IS IT, and for water and gas also the
/// valve, the turn direction and the tools; then ANYTHING ELSE.
class ShutoffBasicsFields extends StatelessWidget {
  const ShutoffBasicsFields({
    super.key,
    this.whereValidator,
    required this.utilityType,
    required this.where,
    required this.tools,
    required this.notes,
    required this.valve,
    required this.turn,
    required this.onValve,
    required this.onTurn,
    required this.onChanged,
    this.afterWhere,
  });

  final String utilityType;
  final TextEditingController where;
  final TextEditingController tools;
  final TextEditingController notes;
  final String? valve;
  final String? turn;
  final ValueChanged<String> onValve;
  final ValueChanged<String> onTurn;
  final VoidCallback onChanged;

  /// Fields that belong right under WHERE IS IT (the electrical panel's).
  final Widget? afterWhere;

  /// Help for the field when it is invalid; null while it is fine.
  final String? Function(String?)? whereValidator;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    final hasValve = utilityType != 'electrical';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraTextField(
          label: ShutoffCopy.whereIsIt,
          controller: where,
          validator: whereValidator,
          required: true,
          maxLines: 3,
          hintText: ShutoffCopy.wherePlaceholder(utilityType),
          helperText: ShutoffCopy.whereHelp,
          onChanged: (_) => onChanged(),
        ),
        if (afterWhere != null) ...[gap, afterWhere!],
        if (hasValve) ...[
          gap,
          SegmentedChoice(
            label: ShutoffCopy.valveType,
            options: const [
              (ShutoffValues.valveLever, ShutoffCopy.valveLever),
              (ShutoffValues.valveBall, ShutoffCopy.valveBall),
            ],
            value: valve,
            onChanged: onValve,
          ),
          gap,
          SegmentedChoice(
            label: ShutoffCopy.whichWay,
            options: const [
              (ShutoffValues.turnClockwise, ShutoffCopy.clockwise),
              (ShutoffValues.turnCounter, ShutoffCopy.counterclockwise),
            ],
            value: turn,
            onChanged: onTurn,
            helper: ShutoffCopy.turnHelp,
          ),
          gap,
          AuroraTextField(
            label: ShutoffCopy.toolsNeeded,
            controller: tools,
            hintText: ShutoffCopy.toolsPlaceholder,
            helperText: ShutoffCopy.toolsHelp,
            onChanged: (_) => onChanged(),
          ),
        ],
        gap,
        AuroraTextField(
          label: ShutoffCopy.anythingElse,
          controller: notes,
          maxLines: 4,
          hintText: utilityType == 'gas'
              ? ShutoffCopy.anythingElsePlaceholderGas
              : ShutoffCopy.anythingElsePlaceholder,
          helperText: ShutoffCopy.anythingElseHelp,
          onChanged: (_) => onChanged(),
        ),
      ],
    );
  }
}
