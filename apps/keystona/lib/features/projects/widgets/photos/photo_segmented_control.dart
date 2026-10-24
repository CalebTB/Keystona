import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';

/// Equal-width segmented control: ink fill on the selected segment, hairline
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
      padding: EdgeInsets.all(a.of(AuroraSpacing.space1) - AuroraBorders.regular),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.md,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) SizedBox(width: a.of(AuroraSpacing.space1)),
            Expanded(
              child: AuroraPressable(
                onTap: () => onChanged(i),
                semanticLabel: labels[i],
                selected: i == selected,
                child: Container(
                  constraints: BoxConstraints(
                    minHeight: a.minControl(AuroraSizes.buttonHeightSm),
                  ),
                  alignment: Alignment.center,
                  padding: a.symmetric(horizontal: AuroraSpacing.space2),
                  decoration: BoxDecoration(
                    color: i == selected ? AuroraColors.ink : null,
                    borderRadius: AuroraRadius.sm,
                  ),
                  child: Text(
                    labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AuroraType.buttonSm.copyWith(
                      color: i == selected
                          ? AuroraColors.paper
                          : AuroraPhotosColors.tabIdleText,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
