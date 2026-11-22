import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_typography.dart';

/// D4: dots under the pages, the current one stretched, and "x of n".
/// Sits on the ink media ground. Reduce Motion: the dot changes at once.
class ViewerPageDots extends StatelessWidget {
  const ViewerPageDots({super.key, required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final duration = AuroraMotion.of(context).duration(AuroraMotion.standard);
    return Semantics(
      label: 'Page ${index + 1} of $count',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < count; i++)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: a.of(AuroraMotionDocs.dotGap) / 2,
                    ),
                    child: AnimatedContainer(
                      duration: duration,
                      curve: AuroraMotion.out,
                      width: a.of(
                        i == index
                            ? AuroraMotionDocs.dotLong
                            : AuroraMotionDocs.dotSize,
                      ),
                      height: a.of(AuroraMotionDocs.dotSize),
                      decoration: BoxDecoration(
                        borderRadius: AuroraRadius.full,
                        color: i == index
                            ? AuroraColors.paper
                            : AuroraOnInk.secondary,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: a.of(AuroraMotionDocs.dotGap)),
            Text(
              '${index + 1} of $count',
              style: AuroraType.meta.copyWith(color: AuroraOnInk.secondary),
            ),
          ],
        ),
      ),
    );
  }
}
