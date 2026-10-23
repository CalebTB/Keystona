import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../home_profile/widgets/shared/dashed_action_button.dart';
import '../../../home_profile/widgets/shared/item_row_group.dart';
import '../../models/shutoff_local.dart';
import '../../presenters/shutoff_local_summary.dart';
import '../../shutoff_copy.dart';
import '../emergency_icons.dart';
import 'shutoff_local_row.dart';

/// "SHUT OFF JUST ONE AREA · 3": the local shutoffs of the water main, each
/// opening to edit, and "+ Add a local shutoff".
class ShutoffLocalsSection extends StatelessWidget {
  const ShutoffLocalsSection({
    super.key,
    required this.locals,
    required this.onOpen,
    required this.onAdd,
  });

  final List<ShutoffLocal> locals;
  final void Function(ShutoffLocal local) onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(ShutoffCopy.localLabel(locals.length), style: AuroraType.label),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        Text(
          ShutoffCopy.localBody,
          style: AuroraType.body.copyWith(color: AuroraColors.inkSubtle),
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        if (locals.isNotEmpty) ...[
          ItemRowGroup(
            children: [
              for (final local in locals)
                ShutoffLocalRow(
                  label: local.label,
                  location: local.locationDescription,
                  summary: ShutoffLocalSummary.line(local),
                  onTap: () => onOpen(local),
                ),
            ],
          ),
          SizedBox(height: a.of(AuroraSpacing.space3)),
        ],
        DashedActionButton(
          icon: EmergencyIcons.add,
          label: ShutoffCopy.addLocal,
          onTap: onAdd,
        ),
      ],
    );
  }
}
