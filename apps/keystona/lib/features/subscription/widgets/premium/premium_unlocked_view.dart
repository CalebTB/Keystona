import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/aurora_audit_premium.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_chip.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../subscription_copy.dart';
import '../plan/plan_back_link.dart';
import 'premium_unlock_row.dart';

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

  static const List<UnlockThing> _things = [
    UnlockThing('Home History Report', 'Share your home’s full record'),
    UnlockThing('Smart Scan, unlimited', 'Read any document into the app'),
    UnlockThing('Unlimited documents', 'No cap on storage'),
    UnlockThing('Projects & budgets', 'Phases, receipts and photos'),
    UnlockThing('Household sharing', 'Add up to 5 people'),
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
    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: a.of(AuroraSpacing.space8),
        children: [
          PlanBackLink(label: SubscriptionCopy.planBack, onTap: widget.onClose),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: a.of(AuroraSpacing.space3),
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: a.of(AuroraSpacing.space5),
                runSpacing: a.of(AuroraSpacing.space3),
                children: [
                  Text(
                    SubscriptionCopy.premiumTitle,
                    style: AuroraUnlockType.title,
                  ),
                  UnlockPop(
                    animation: chip,
                    fromScale: AuroraMotionPremium.unlockChipFromScale,
                    reduce: reduce,
                    child: const StatusChip.done(
                      label: SubscriptionCopy.premiumOn,
                    ),
                  ),
                ],
              ),
              Text(
                SubscriptionCopy.premiumOnTitle,
                style: AuroraUnlockType.subtitle,
              ),
            ],
          ),
          DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: AuroraRadius.banner,
              border: Border.all(
                color: AuroraColors.inkBorder,
                width: AuroraBorders.regular,
              ),
            ),
            child: ClipRRect(
              borderRadius: AuroraRadius.banner,
              child: Column(
                children: [
                  for (var i = 0; i < PremiumUnlockedView._things.length; i++)
                    UnlockRow(
                      thing: PremiumUnlockedView._things[i],
                      divider: i > 0,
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
            ),
          ),
          if (end != null)
            FadeTransition(
              opacity: renew,
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: a.of(AuroraSpacing.space1),
                children: [
                  Text(
                    '${widget.willRenew ? SubscriptionCopy.premiumRenews : SubscriptionCopy.premiumEnds} '
                    '${DateFormat.yMMMd().format(end)} ·',
                    style: AuroraUnlockType.renewal,
                  ),
                  AuroraPressable(
                    onTap: widget.onManage,
                    semanticLabel: SubscriptionCopy.premiumManage,
                    enforceTouchTarget: true,
                    child: Text(
                      SubscriptionCopy.premiumManage,
                      style: AuroraUnlockType.manage,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
