import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../home_copy.dart';
import '../healthy/home_healthy_copy.dart';

/// The lime "Done · will sync" pill that replaces Mark done while offline
/// (kit 2.29). Tapping it takes the check-off back.
class QueuedDoneButton extends StatelessWidget {
  const QueuedDoneButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      enforceTouchTarget: false,
      semanticLabel: HomeHealthyCopy.undoQueuedLabel,
      child: ExcludeSemantics(
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: a.of(AuroraSpacing.pillH)),
          constraints: BoxConstraints(
            minHeight: a.minControl(AuroraSizes.buttonHeight),
          ),
          decoration: BoxDecoration(
            color: AuroraColors.lime,
            borderRadius: AuroraRadius.full,
            border: Border.all(
              color: AuroraColors.limeDeep,
              width: AuroraBorders.emphasis,
            ),
          ),
          child: Text(
            HomeCopy.doneWillSync,
            textAlign: TextAlign.center,
            style: AuroraType.button.copyWith(color: AuroraColors.limeDeep),
          ),
        ),
      ),
    );
  }
}
