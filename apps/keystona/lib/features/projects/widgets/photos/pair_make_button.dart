import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../photos_copy.dart';
import 'photo_dashed_box.dart';

/// Dashed "Make a pair" row with its hint underneath.
class PairMakeButton extends StatelessWidget {
  const PairMakeButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraPressable(
          onTap: onTap,
          semanticLabel: PhotosCopy.makePair,
          child: PhotoDashedBox(
            radius: AuroraRadius.lg,
            child: Container(
              constraints: BoxConstraints(
                minHeight: a.minControl(AuroraSizes.buttonHeightLg),
              ),
              padding: a.symmetric(horizontal: AuroraSpacing.space6),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.view_column_outlined,
                    size: a.of(AuroraIconSizes.lg),
                    color: AuroraColors.ink,
                  ),
                  SizedBox(width: a.of(AuroraSpacing.space3)),
                  Flexible(
                    child: Text(PhotosCopy.makePair, style: AuroraType.button),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space4)),
        Text(
          PhotosCopy.makePairHint,
          style: AuroraType.helper,
        ),
      ],
    );
  }
}
