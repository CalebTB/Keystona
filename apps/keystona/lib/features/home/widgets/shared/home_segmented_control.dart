import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_glide_group.dart';

/// Pill segmented control of the This week panel (ink selected segment).
/// Same look as the Projects one; kept in Home so the feature has no
/// cross-feature widget dependency. C13: the ink pill glides to the tapped
/// segment.
class HomeSegmentedControl extends StatelessWidget {
  const HomeSegmentedControl({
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
          constraints: BoxConstraints(
            minHeight: a.of(AuroraHomeTabSizes.segmentHeight),
          ),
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
              style: AuroraHomeTabType.segment.copyWith(color: color),
            ),
          ),
        ),
      ),
    );
  }
}
