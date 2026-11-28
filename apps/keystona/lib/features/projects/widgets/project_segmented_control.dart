import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_glide_group.dart';

/// A pill-shaped segmented control. C13: the ink pill glides and resizes to
/// the tapped segment while the labels swap colour.
class ProjectSegmentedControl extends StatelessWidget {
  const ProjectSegmentedControl({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.segmentHeight = AuroraProjectSizes.segmentHeight,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  /// Token height; scaled here (the padding brings the control to 44 pt).
  final double segmentHeight;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: EdgeInsets.all(a.of(AuroraSpacing.space1)),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.full,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: AuroraGlideGroup<int>(
        values: [for (var i = 0; i < labels.length; i++) i],
        selected: selected,
        onChanged: onChanged,
        wrap: false,
        spacing: a.of(AuroraSpacing.space1),
        semanticLabelOf: (i) => labels[i],
        itemBuilder: (context, i, isSelected) => Container(
          constraints: BoxConstraints(minHeight: a.of(segmentHeight)),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: a.of(AuroraSpacing.space2)),
          child: AuroraGlideLabel(
            selected: isSelected,
            selectedColor: AuroraColors.paper,
            unselectedColor: AuroraColors.inkSubtle,
            builder: (context, color) => Text(
              labels[i],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AuroraProjectType.segment.copyWith(color: color),
            ),
          ),
        ),
      ),
    );
  }
}
