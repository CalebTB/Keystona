import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_tasks_c.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_field_chrome.dart';
import '../../task_form_copy.dart';

/// The fixed "Belongs to: Around the house" field of a reminder that is not
/// tied to a system or appliance. It is shown instead of the picker and is
/// not tappable: the choice was made on the screen that opened the form.
class TaskHouseField extends StatelessWidget {
  const TaskHouseField({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuroraFieldLabel(
          label: TaskFormCopy.houseLabel,
          isRequired: false,
        ),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        Semantics(
          label: '${TaskFormCopy.houseLabel}, ${TaskFormCopy.houseName}',
          excludeSemantics: true,
          child: AuroraFieldBox(
            padding: a.symmetric(
              horizontal: AuroraSpacing.space6,
              vertical: AuroraSpacing.space3,
            ),
            child: Row(
              children: [
                Container(
                  width: a.of(AuroraTasksCSizes.linkTile),
                  height: a.of(AuroraTasksCSizes.linkTile),
                  decoration: BoxDecoration(
                    borderRadius: AuroraRadius.tile,
                    border: Border.all(
                      color: AuroraColors.inkTileBorder,
                      width: AuroraBorders.regular,
                    ),
                  ),
                  child: Icon(
                    Icons.home_outlined,
                    size: a.of(AuroraTasksCSizes.linkTileGlyph),
                    color: AuroraColors.ink,
                  ),
                ),
                SizedBox(width: a.of(AuroraSpacing.space4)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        TaskFormCopy.houseName,
                        style: AuroraType.h3.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: a.of(AuroraSpacing.space1)),
                      Text(TaskFormCopy.houseMeta, style: AuroraType.meta),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
