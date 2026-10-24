import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../projects_copy.dart';

/// The search box on the Projects tab (shown once there are enough projects).
class ProjectsSearchField extends StatelessWidget {
  const ProjectsSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: a.minControl(AuroraSizes.minTouch)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.md,
          border: Border.all(
            color: AuroraColors.inkBorder,
            width: AuroraBorders.regular,
          ),
        ),
        child: Row(
          children: [
            SizedBox(width: a.of(AuroraSpacing.space6)),
            Icon(
              CupertinoIcons.search,
              size: a.of(AuroraIconSizes.md),
              color: AuroraColors.inkPlaceholder,
            ),
            SizedBox(width: a.of(AuroraSpacing.space4)),
            Expanded(
              child: Semantics(
                label: ProjectsCopy.searchLabel,
                textField: true,
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  textInputAction: TextInputAction.search,
                  style: AuroraType.input,
                  cursorColor: AuroraColors.cobalt,
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: ProjectsCopy.searchHint,
                    hintStyle: AuroraType.input.copyWith(
                      color: AuroraColors.inkPlaceholder,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: a.of(AuroraSpacing.space5),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
          ],
        ),
      ),
    );
  }
}
