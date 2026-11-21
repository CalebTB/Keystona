import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_chip.dart';
import '../../../../core/widgets/aurora/aurora_text_field.dart';
import '../../models/shutoff_local.dart';
import '../../presenters/shutoff_values.dart';
import '../../shutoff_copy.dart';
import 'segmented_choice.dart';

/// The Local sheet's fields: WHAT DOES IT CONTROL with quick chips, WHERE IS
/// IT, HANDLE, WHICH WAY TO TURN IT and ANYTHING ELSE.
class ShutoffLocalFields extends StatelessWidget {
  const ShutoffLocalFields({
    super.key,
    this.whereValidator,
    this.controlValidator,
    required this.control,
    required this.where,
    required this.notes,
    required this.handle,
    required this.turn,
    required this.onHandle,
    required this.onTurn,
    required this.onChanged,
  });

  final TextEditingController control;
  final TextEditingController where;
  final TextEditingController notes;
  final String? handle;
  final String? turn;
  final ValueChanged<String> onHandle;
  final ValueChanged<String> onTurn;
  final VoidCallback onChanged;

  /// Help for the field when it is invalid; null while it is fine.
  final String? Function(String?)? controlValidator;

  /// Help for the field when it is invalid; null while it is fine.
  final String? Function(String?)? whereValidator;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraTextField(
          label: ShutoffCopy.control,
          controller: control,
          validator: controlValidator,
          required: true,
          hintText: ShutoffCopy.controlPlaceholder,
          onChanged: (_) => onChanged(),
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Wrap(
          spacing: a.of(AuroraSpacing.space2),
          runSpacing: a.of(AuroraSpacing.space2),
          children: [
            for (final chip in ShutoffCopy.controlChips)
              FilterPill(
                label: chip,
                selected: control.text == chip,
                onTap: () {
                  control.text = chip;
                  onChanged();
                },
              ),
          ],
        ),
        gap,
        AuroraTextField(
          label: ShutoffCopy.whereIsIt,
          controller: where,
          validator: whereValidator,
          required: true,
          maxLines: 3,
          hintText: ShutoffCopy.localWherePlaceholder,
          onChanged: (_) => onChanged(),
        ),
        gap,
        SegmentedChoice(
          label: ShutoffCopy.handle,
          compact: true,
          options: const [
            (ShutoffHandleTypes.oval, ShutoffCopy.handleOval),
            (ShutoffHandleTypes.lever, ShutoffCopy.handleLever),
            (ShutoffHandleTypes.wheel, ShutoffCopy.handleWheel),
          ],
          value: handle,
          onChanged: onHandle,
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
          helper: ShutoffCopy.localTurnHelp,
        ),
        gap,
        AuroraTextField(
          label: ShutoffCopy.anythingElse,
          controller: notes,
          maxLines: 3,
          hintText: ShutoffCopy.localNotesPlaceholder,
          onChanged: (_) => onChanged(),
        ),
      ],
    );
  }
}
