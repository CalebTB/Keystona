import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_audit_premium.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';

/// One line of the unlocked list: its title and what it gives.
class UnlockThing {
  const UnlockThing(this.title, this.body);

  final String title;
  final String body;
}

/// Fades in and, unless [reduce], grows from [fromScale].
class UnlockPop extends StatelessWidget {
  const UnlockPop({
    super.key,
    required this.animation,
    required this.fromScale,
    required this.reduce,
    required this.child,
  });

  final Animation<double> animation;
  final double fromScale;
  final bool reduce;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: reduce
              ? child
              : Transform.scale(
                  scale: fromScale + (1 - fromScale) * t,
                  child: child,
                ),
        );
      },
      child: child,
    );
  }
}

class UnlockRow extends StatelessWidget {
  const UnlockRow({
    super.key,
    required this.thing,
    required this.divider,
    required this.lift,
    required this.lockOut,
    required this.check,
    required this.name,
    required this.reduce,
  });

  final UnlockThing thing;
  final bool divider;
  final Animation<double> lift;
  final Animation<double> lockOut;
  final Animation<double> check;
  final Animation<double> name;
  final bool reduce;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final tile = a.of(AuroraUnlockSizes.tile);
    final lockGlyph = a.of(AuroraUnlockSizes.lockGlyph);
    final checkCircle = a.of(AuroraUnlockSizes.checkCircle);
    final checkGlyph = a.of(AuroraUnlockSizes.checkGlyph);
    return Semantics(
      label: '${thing.title}. ${thing.body}',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: divider
                ? const Border(
                    top: BorderSide(
                      color: AuroraColors.inkBorder,
                      width: AuroraBorders.hairline,
                    ),
                  )
                : null,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: a.of(AuroraUnlockSizes.rowMin),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: a.of(AuroraUnlockSizes.rowPadH),
                vertical: a.of(AuroraUnlockSizes.rowPadV),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: a.of(AuroraUnlockSizes.rowGap),
                children: [
                  SizedBox.square(
                    dimension: tile,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AnimatedBuilder(
                          animation: Listenable.merge([lift, lockOut]),
                          builder: (context, child) {
                            final open = lockOut.value;
                            final lockScale = reduce
                                ? 1.0
                                : 1 -
                                      (1 -
                                              AuroraMotionPremium
                                                  .unlockLockEndScale) *
                                          open;
                            return Opacity(
                              opacity: (1 - open).clamp(0.0, 1.0),
                              child: reduce
                                  ? child
                                  : Transform.translate(
                                      offset: Offset(
                                        0,
                                        -a.of(
                                              AuroraMotionPremium.unlockLiftUp,
                                            ) *
                                            lift.value,
                                      ),
                                      child: Transform.rotate(
                                        angle:
                                            AuroraMotionPremium
                                                .unlockTiltTurns *
                                            lift.value *
                                            2 *
                                            math.pi,
                                        child: Transform.scale(
                                          scale: lockScale,
                                          child: child,
                                        ),
                                      ),
                                    ),
                            );
                          },
                          child: Icon(
                            Icons.lock_outline_rounded,
                            size: lockGlyph,
                            color: AuroraColors.inkPlaceholder,
                          ),
                        ),
                        UnlockPop(
                          animation: check,
                          fromScale: AuroraMotionPremium.unlockCheckFromScale,
                          reduce: reduce,
                          child: Container(
                            width: checkCircle,
                            height: checkCircle,
                            decoration: const BoxDecoration(
                              color: AuroraColors.lime,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check_rounded,
                              size: checkGlyph,
                              color: AuroraColors.oliveDeep,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: a.of(AuroraSpacing.space1),
                      children: [
                        AnimatedBuilder(
                          animation: name,
                          builder: (context, _) => Text(
                            thing.title,
                            style: AuroraUnlockType.rowTitle.copyWith(
                              color: Color.lerp(
                                AuroraColors.inkPlaceholder,
                                AuroraColors.ink,
                                name.value,
                              ),
                            ),
                          ),
                        ),
                        Text(thing.body, style: AuroraUnlockType.rowBody),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
