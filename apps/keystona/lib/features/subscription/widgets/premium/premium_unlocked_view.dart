import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_subscription.dart';
import '../../../../core/widgets/aurora/aurora_chip.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../subscription_copy.dart';

class _Unlock {
  const _Unlock(this.title, this.body);

  final String title;
  final String body;
}

/// Premium unlocked (D12, board MxPremium): after the server confirms the
/// entitlement, each lock pops open into a lime check 280 ms apart and the
/// names go from gray to navy; then "PREMIUM IS ON" pops in and the renewal
/// line fades up. No confetti.
///
/// Plays once when it is first built. Only build it when the subscription
/// state has just flipped to premium (S10), never for an account that was
/// already premium. Under Reduce Motion every lock crossfades to its check at
/// once.
class PremiumUnlockedView extends StatefulWidget {
  const PremiumUnlockedView({
    super.key,
    required this.expiresAt,
    required this.willRenew,
    required this.onManage,
    required this.onClose,
  });

  /// The store's next renewal (or end) date; the line is left out when null.
  final DateTime? expiresAt;
  final bool willRenew;
  final VoidCallback onManage;
  final VoidCallback onClose;

  static const List<_Unlock> _things = [
    _Unlock('Home History Report', 'Share your home’s full record'),
    _Unlock('Smart Scan, unlimited', 'Read any document into the app'),
    _Unlock('Unlimited documents', 'No cap on storage'),
    _Unlock('Projects & budgets', 'Phases, receipts and photos'),
    _Unlock('Household sharing', 'Add up to 5 people'),
  ];

  @override
  State<PremiumUnlockedView> createState() => _PremiumUnlockedViewState();
}

class _PremiumUnlockedViewState extends State<PremiumUnlockedView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  bool _started = false;

  Duration get _total =>
      AuroraMotionPremium.unlockRenewAt + AuroraMotionPremium.unlockRenew;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: _total);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final motion = AuroraMotion.of(context);
    if (motion.animates()) {
      _c.forward();
    } else {
      _c.duration = AuroraMotion.fade;
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Progress 0..1 of a span that starts [at] after the unlock began.
  Animation<double> _span(Duration at, Duration length, Curve curve) {
    final reduce = !AuroraMotion.of(context).animates();
    final total = _total.inMicroseconds;
    final begin = reduce ? 0.0 : at.inMicroseconds / total;
    final end = reduce ? 1.0 : (at + length).inMicroseconds / total;
    return CurvedAnimation(
      parent: _c,
      curve: Interval(begin, end, curve: curve),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final reduce = !AuroraMotion.of(context).animates();
    final chip = _span(
      AuroraMotionPremium.unlockChipAt,
      AuroraMotionPremium.unlockChip,
      AuroraMotion.overshoot,
    );
    final renew = _span(
      AuroraMotionPremium.unlockRenewAt,
      AuroraMotionPremium.unlockRenew,
      AuroraMotion.out,
    );
    final end = widget.expiresAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: a.of(AuroraSubSizes.paywallGap),
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AuroraPressable(
            onTap: widget.onClose,
            semanticLabel: SubscriptionCopy.closeSemantics,
            child: SizedBox.square(
              dimension: a.minControl(AuroraSizes.minTouch),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Icon(
                  Icons.close_rounded,
                  size: a.of(AuroraSubSizes.closeGlyph),
                  color: AuroraColors.ink,
                ),
              ),
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: _Pop(
            animation: chip,
            fromScale: AuroraMotionPremium.unlockChipFromScale,
            reduce: reduce,
            child: const StatusChip.done(label: SubscriptionCopy.premiumOn),
          ),
        ),
        Text(
          SubscriptionCopy.premiumOnTitle,
          style: AuroraSubType.paywallHeadline,
        ),
        Column(
          spacing: a.of(AuroraSpacing.space7),
          children: [
            for (var i = 0; i < PremiumUnlockedView._things.length; i++)
              _UnlockRow(
                thing: PremiumUnlockedView._things[i],
                lift: _span(
                  AuroraMotionPremium.unlockStagger * i,
                  AuroraMotionPremium.unlockLift,
                  AuroraMotion.out,
                ),
                lockOut: _span(
                  AuroraMotionPremium.unlockStagger * i +
                      AuroraMotionPremium.unlockLockOutAt,
                  AuroraMotionPremium.unlockLockOut,
                  AuroraMotion.inn,
                ),
                check: _span(
                  AuroraMotionPremium.unlockStagger * i +
                      AuroraMotionPremium.unlockCheckAt,
                  AuroraMotionPremium.unlockCheck,
                  AuroraMotion.overshoot,
                ),
                name: _span(
                  AuroraMotionPremium.unlockStagger * i +
                      AuroraMotionPremium.unlockNameAt,
                  AuroraMotionPremium.unlockName,
                  AuroraMotion.out,
                ),
                reduce: reduce,
              ),
          ],
        ),
        if (end != null)
          FadeTransition(
            opacity: renew,
            child: Row(
              spacing: a.of(AuroraSpacing.space3),
              children: [
                Flexible(
                  child: Text(
                    '${widget.willRenew ? SubscriptionCopy.premiumRenews : SubscriptionCopy.premiumEnds} '
                    '${DateFormat.yMMMd().format(end)}',
                    style: AuroraSubType.caption,
                  ),
                ),
                AuroraPressable(
                  onTap: widget.onManage,
                  semanticLabel: SubscriptionCopy.premiumManage,
                  enforceTouchTarget: true,
                  child: Text(
                    SubscriptionCopy.premiumManage,
                    style: AuroraSubType.link,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Fades in and, unless [reduce], grows from [fromScale].
class _Pop extends StatelessWidget {
  const _Pop({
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

class _UnlockRow extends StatelessWidget {
  const _UnlockRow({
    required this.thing,
    required this.lift,
    required this.lockOut,
    required this.check,
    required this.name,
    required this.reduce,
  });

  final _Unlock thing;
  final Animation<double> lift;
  final Animation<double> lockOut;
  final Animation<double> check;
  final Animation<double> name;
  final bool reduce;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final tile = a.of(AuroraMotionPremium.unlockTile);
    final glyph = a.of(AuroraMotionPremium.unlockGlyph);
    return Semantics(
      label: '${thing.title}. ${thing.body}',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: a.of(AuroraSpacing.space5),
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
                          : 1 - (1 - AuroraMotionPremium.unlockLockEndScale) * open;
                      return Opacity(
                        opacity: (1 - open).clamp(0.0, 1.0),
                        child: reduce
                            ? child
                            : Transform.translate(
                                offset: Offset(
                                  0,
                                  -a.of(AuroraMotionPremium.unlockLiftUp) *
                                      lift.value,
                                ),
                                child: Transform.rotate(
                                  angle:
                                      AuroraMotionPremium.unlockTiltTurns *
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
                      size: glyph,
                      color: AuroraColors.inkPlaceholder,
                    ),
                  ),
                  _Pop(
                    animation: check,
                    fromScale: AuroraMotionPremium.unlockCheckFromScale,
                    reduce: reduce,
                    child: Container(
                      width: tile,
                      height: tile,
                      decoration: const BoxDecoration(
                        color: AuroraColors.lime,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: glyph,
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
                      style: AuroraSubType.featureTitle.copyWith(
                        color: Color.lerp(
                          AuroraColors.inkPlaceholder,
                          AuroraColors.ink,
                          name.value,
                        ),
                      ),
                    ),
                  ),
                  Text(thing.body, style: AuroraSubType.featureBody),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
