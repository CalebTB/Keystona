import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_chip.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../contractors_copy.dart';

/// One scheduled payment: a mark (olive check when paid, cobalt ring when
/// not), the label and its dates, the amount, and "No receipt" while a paid
/// payment has none. Tapping opens the payment's editor.
class ContractorPaymentRow extends StatelessWidget {
  const ContractorPaymentRow({
    super.key,
    required this.label,
    required this.meta,
    required this.amount,
    required this.paid,
    required this.noReceipt,
    required this.onTap,
  });

  final String label;
  final String meta;
  final String amount;
  final bool paid;
  final bool noReceipt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: '$label, $amount, ${paid ? 'paid' : 'not paid'}',
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraPeopleSizes.payRowMin),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: a.of(AuroraSpacing.space4)),
          child: Row(
            children: [
              _Mark(paid: paid),
              SizedBox(width: a.of(AuroraSpacing.space6)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AuroraPeopleType.itemTitle),
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Wrap(
                      spacing: a.of(AuroraSpacing.space3),
                      runSpacing: a.of(AuroraSpacing.space1),
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(meta, style: AuroraType.meta),
                        if (paid && noReceipt)
                          const StatusChip(
                            label: ContractorsCopy.noReceipt,
                            background: AuroraColors.paper,
                            foreground: AuroraColors.amberDeep,
                            borderColor: AuroraColors.amber,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space4)),
              Text(amount, style: AuroraPeopleType.moneyLine),
            ],
          ),
        ),
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.paid});

  final bool paid;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final side = a.of(AuroraPeopleSizes.payMark);
    return Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: paid ? AuroraColors.limeDeep : null,
        border: paid
            ? null
            : Border.all(
                color: AuroraColors.cobalt,
                width: AuroraBorders.emphasis,
              ),
      ),
      child: paid
          ? Icon(
              Icons.check,
              size: a.of(AuroraIconSizes.sm),
              color: AuroraColors.lime,
            )
          : null,
    );
  }
}
