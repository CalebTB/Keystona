import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_emergency_insurance.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../insurance_copy.dart';
import '../../models/insurance_policy.dart';
import '../../services/insurance_summary.dart';
import '../insurance_policy_card.dart';
import 'insurance_not_covered_card.dart';
import 'insurance_renewal_nudge.dart';
import 'insurance_stat_tiles.dart';

/// Everything under the header when the property has policies: the two stat
/// tiles, the renewal nudge, the policy cards and the Flood gap.
class InsuranceListContent extends StatelessWidget {
  const InsuranceListContent({
    super.key,
    required this.policies,
    required this.now,
    required this.onOpen,
    required this.onMenu,
    required this.onClaims,
    required this.onPdf,
    required this.onAddFlood,
  });

  final List<InsurancePolicy> policies;
  final DateTime now;
  final void Function(InsurancePolicy policy) onOpen;
  final void Function(InsurancePolicy policy) onMenu;
  final void Function(String phone) onClaims;
  final void Function(String documentId) onPdf;
  final VoidCallback onAddFlood;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final next = InsuranceSummary.nextRenewal(policies, now);
    final nextDays = next == null
        ? null
        : InsuranceSummary.daysUntilRenewal(next, now);
    final showNudge = next != null && InsuranceSummary.isRenewalSoon(nextDays);
    final gap = SizedBox(height: a.of(AuroraInsurance.blockGap));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InsuranceStatTiles(
          yearlyValue: InsuranceSummary.money(
            InsuranceSummary.yearlyTotal(policies),
          ),
          yearlyCaption: InsuranceCopy.yearlyCaption(policies.length),
          renewalValue: nextDays == null
              ? null
              : InsuranceCopy.daysValue(nextDays),
        ),
        if (showNudge) ...[
          gap,
          InsuranceRenewalNudge(
            title: InsuranceCopy.nudgeTitle(
              InsuranceCopy.kindName(next.policyType),
              nextDays!,
            ),
            onTap: () => onOpen(next),
          ),
        ],
        gap,
        for (var i = 0; i < policies.length; i++) ...[
          if (i > 0) SizedBox(height: a.of(AuroraInsurance.cardGap)),
          _card(policies[i]),
        ],
        if (InsuranceSummary.floodMissing(policies)) ...[
          gap,
          InsuranceNotCoveredCard(onAddFlood: onAddFlood),
        ],
      ],
    );
  }

  Widget _card(InsurancePolicy p) {
    final phone = p.claimsPhone?.trim();
    final doc = p.linkedDocumentId;
    return InsurancePolicyCard(
      key: ValueKey(p.id),
      policy: p,
      now: now,
      onTap: () => onOpen(p),
      onLongPress: () => onMenu(p),
      onClaims: phone == null || phone.isEmpty ? null : () => onClaims(phone),
      onPdf: doc == null ? null : () => onPdf(doc),
    );
  }
}
