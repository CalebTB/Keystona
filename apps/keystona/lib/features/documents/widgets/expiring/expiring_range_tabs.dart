import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_docs_c.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_glide_group.dart';
import '../../models/expiring_groups.dart';

/// "30 days | 90 days | All" segmented control. C13: the ink pill glides and
/// resizes to the tapped option. The pill is short, the control keeps a 44 pt
/// touch target: a tap on the border or the gap above and below an option
/// still picks the option under it.
class ExpiringRangeTabs extends StatelessWidget {
  const ExpiringRangeTabs({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final ExpiringRange selected;
  final ValueChanged<ExpiringRange> onSelect;

  void _pickAt(BuildContext context, double dx) {
    final box = context.findRenderObject();
    if (box is! RenderBox || box.size.width <= 0) return;
    final values = ExpiringRange.values;
    final index = (dx / box.size.width * values.length).floor().clamp(
      0,
      values.length - 1,
    );
    onSelect(values[index]);
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Builder(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) => _pickAt(context, d.localPosition.dx),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AuroraSizes.minTouch),
          child: Center(
            child: Container(
              padding: a.all(AuroraDocsCSizes.rangeTabsPad),
              decoration: BoxDecoration(
                borderRadius: AuroraRadius.full,
                border: Border.all(
                  color: AuroraColors.inkTileBorder,
                  width: AuroraBorders.regular,
                ),
              ),
              child: AuroraGlideGroup<ExpiringRange>(
                values: ExpiringRange.values,
                selected: selected,
                onChanged: onSelect,
                wrap: false,
                semanticLabelOf: (range) => range.label,
                itemBuilder: (context, range, isSelected) => Container(
                  constraints: BoxConstraints(
                    minHeight: a.of(AuroraDocsCSizes.rangeTabHeight),
                  ),
                  alignment: Alignment.center,
                  child: AuroraGlideLabel(
                    selected: isSelected,
                    selectedColor: AuroraColors.paper,
                    unselectedColor: AuroraColors.inkBody,
                    builder: (context, color) => Text(
                      range.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AuroraType.buttonSm.copyWith(color: color),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
