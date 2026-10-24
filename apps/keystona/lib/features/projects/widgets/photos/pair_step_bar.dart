import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../photos_copy.dart';
import '../../services/pair_draft.dart';

/// BEFORE · AFTER · LINE UP: done steps olive with a check, the current one
/// cobalt, the next outline only.
class PairStepBar extends StatelessWidget {
  const PairStepBar({super.key, required this.step});

  final PairStep step;

  static const _labels = [
    PhotosCopy.stepBefore,
    PhotosCopy.stepAfter,
    PhotosCopy.stepLineUp,
  ];

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final current = step.index;
    return Row(
      children: [
        for (var i = 0; i < _labels.length; i++) ...[
          if (i > 0) SizedBox(width: a.of(AuroraSpacing.space2)),
          Expanded(
            child: Semantics(
              label: _labels[i],
              selected: i == current,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: a.of(AuroraSpacing.space1),
                    decoration: BoxDecoration(
                      borderRadius: AuroraRadius.bar,
                      color: i < current
                          ? AuroraColors.olive
                          : i == current
                              ? AuroraColors.cobalt
                              : null,
                      border: i > current
                          ? Border.all(
                              color: AuroraColors.inkInputBorder,
                              width: AuroraBorders.regular,
                            )
                          : null,
                    ),
                  ),
                  SizedBox(height: a.of(AuroraSpacing.space2)),
                  Text(
                    '${i < current ? '✓ ' : ''}${_labels[i]}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AuroraPhotosType.step.copyWith(
                      color: i < current
                          ? AuroraColors.olive
                          : i == current
                              ? AuroraColors.cobalt
                              : AuroraPhotosColors.stepIdleText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
