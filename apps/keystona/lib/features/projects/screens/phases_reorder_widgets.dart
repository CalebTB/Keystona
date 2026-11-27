import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_motion.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../phases_copy.dart';

/// D7 (MxReorder `G12`): the lime "Order saved" chip under the
/// list after a reorder saves.
class PhasesOrderSavedChip extends StatelessWidget {
  const PhasesOrderSavedChip({super.key, required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final motion = AuroraMotion.of(context);
    return AnimatedSize(
      duration: motion.jump(AuroraMotion.row),
      curve: AuroraMotion.out,
      alignment: Alignment.topLeft,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: motion.duration(AuroraMotion.row),
        curve: AuroraMotion.out,
        child: visible
            ? Padding(
                padding: EdgeInsets.only(top: a.of(AuroraSpacing.space5)),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Semantics(
                    liveRegion: true,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AuroraColors.lime,
                        borderRadius: AuroraRadius.full,
                      ),
                      child: Padding(
                        padding: a.symmetric(
                          horizontal: AuroraSpacing.space4,
                          vertical: AuroraSpacing.space2,
                        ),
                        child: Text(
                          PhasesCopy.orderSaved,
                          style: AuroraType.chip.copyWith(
                            color: AuroraColors.oliveDeep,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : const SizedBox(width: double.infinity),
      ),
    );
  }
}
