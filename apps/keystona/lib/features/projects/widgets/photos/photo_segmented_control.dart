import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_glide_group.dart';

/// Equal-width segmented control: gliding ink pill (C13) on the selected segment, hairline
/// frame (kit: ProjectPhotos views, PairAlign Slide / Fade).
class PhotoSegmentedControl extends StatelessWidget {
  const PhotoSegmentedControl({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: EdgeInsets.all(
        a.of(AuroraSpacing.space1) - AuroraBorders.regular,
      ),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.md,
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
          constraints: BoxConstraints(
            minHeight: a.minControl(AuroraSizes.buttonHeightSm),
          ),
          alignment: Alignment.center,
          padding: a.symmetric(horizontal: AuroraSpacing.space2),
          child: AuroraGlideLabel(
            selected: isSelected,
            selectedColor: AuroraColors.paper,
            unselectedColor: AuroraPhotosColors.tabIdleText,
            builder: (context, color) => Text(
              labels[i],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AuroraType.buttonSm.copyWith(color: color),
            ),
          ),
        ),
      ),
    );
  }
}
