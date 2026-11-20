import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_emergency_insurance.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../insurance_copy.dart';
import '../models/insurance_policy.dart';
import '../services/insurance_summary.dart';
import 'insurance/insurance_card_footer.dart';
import 'insurance/insurance_detail_rows.dart';
import 'insurance/insurance_renewal_pill.dart';

/// One policy: icon, kind and carrier, its figures, the renewal pill and the
/// Claims line / Policy PDF buttons. The outline is amber inside the renewal
/// window. Tap edits, long-press opens the menu (kit: no ... buttons).
class InsurancePolicyCard extends StatelessWidget {
  const InsurancePolicyCard({
    super.key,
    required this.policy,
    required this.now,
    required this.onTap,
    required this.onLongPress,
    this.onClaims,
    this.onPdf,
  });

  final InsurancePolicy policy;

  /// Today, passed in so the card never reads the clock.
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  /// Null hides the Claims line button (no claims phone).
  final VoidCallback? onClaims;

  /// Null hides the Policy PDF button (no linked document).
  final VoidCallback? onPdf;

  static IconData iconFor(String policyType) => switch (policyType) {
        'homeowners' => Icons.shield_outlined,
        'umbrella' => Icons.umbrella_outlined,
        'home_warranty' => Icons.edit_outlined,
        'flood' => Icons.water_outlined,
        'earthquake' => Icons.vibration,
        _ => Icons.shield_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final days = InsuranceSummary.daysUntilRenewal(policy, now);
    final soon = InsuranceSummary.isRenewalSoon(days);
    final pill = InsuranceSummary.renewalPill(policy, now);
    final rows = InsuranceSummary.rows(policy);
    final kind = InsuranceCopy.kindName(policy.policyType);
    final radius = BorderRadius.circular(a.of(AuroraInsurance.cardRadius));

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: soon ? AuroraColors.amber : AuroraColors.inkBorder,
          width: soon ? AuroraBorders.emphasis : AuroraBorders.regular,
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuroraPressable(
              onTap: onTap,
              onLongPress: onLongPress,
              semanticLabel: '$kind, ${policy.carrier}',
              child: Padding(
                padding: a.all(AuroraSpacing.space6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Header(
                      icon: iconFor(policy.policyType),
                      kind: kind,
                      carrierLine: InsuranceSummary.carrierLine(policy),
                    ),
                    if (rows.isNotEmpty) ...[
                      SizedBox(height: a.of(AuroraSpacing.space3)),
                      InsuranceDetailRows(rows: rows),
                    ],
                    if (pill != null) ...[
                      SizedBox(height: a.of(AuroraSpacing.space5)),
                      InsuranceRenewalPill(label: pill, soon: soon),
                    ],
                  ],
                ),
              ),
            ),
            InsuranceCardFooter(onClaims: onClaims, onPdf: onPdf),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.icon,
    required this.kind,
    required this.carrierLine,
  });

  final IconData icon;
  final String kind;
  final String carrierLine;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      children: [
        Container(
          width: a.of(AuroraInsurance.iconTile),
          height: a.of(AuroraInsurance.iconTile),
          decoration: BoxDecoration(
            borderRadius:
                BorderRadius.circular(a.of(AuroraInsurance.iconTileRadius)),
            border: Border.all(
              color: AuroraColors.inkTileBorder,
              width: AuroraBorders.regular,
            ),
          ),
          child: Icon(
            icon,
            size: a.of(AuroraInsurance.iconTileGlyph),
            color: AuroraColors.ink,
          ),
        ),
        SizedBox(width: a.of(AuroraSpacing.space5)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                kind,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuroraType.bodyLg.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                carrierLine,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AuroraType.label,
              ),
            ],
          ),
        ),
        SizedBox(width: a.of(AuroraSpacing.space3)),
        Icon(
          CupertinoIcons.chevron_right,
          size: a.of(AuroraInsurance.chevron),
          color: AuroraColors.inkPlaceholder,
        ),
      ],
    );
  }
}
