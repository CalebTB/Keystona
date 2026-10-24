import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_button.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../contractors_copy.dart';
import 'projdoc_bar.dart';

/// The "On this project" card: the contractor's phase, what has been paid
/// with a bar, the payment rows, and the buttons that mark the next payment
/// paid or add another payment.
class ContractorProjectCard extends StatelessWidget {
  const ContractorProjectCard({
    super.key,
    required this.phaseLine,
    required this.paidText,
    required this.ofText,
    required this.fraction,
    required this.paidInFull,
    required this.payments,
    required this.onAddPayment,
    required this.onOtherPayment,
    this.dateRange,
    this.onPhaseTap,
    this.primaryLabel,
    this.onPrimary,
    this.primaryIsUndo = false,
  });

  final String phaseLine;
  final String? dateRange;
  final VoidCallback? onPhaseTap;

  /// `$1,400`, big.
  final String paidText;

  /// `of $2,800 paid`.
  final String ofText;
  final double fraction;
  final bool paidInFull;

  /// The payment rows (empty shows a hint).
  final List<Widget> payments;
  final VoidCallback onAddPayment;
  final VoidCallback onOtherPayment;

  /// "Mark balance paid", or "Undo" right after; null hides it.
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final bool primaryIsUndo;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final rows = <Widget>[];
    for (var i = 0; i < payments.length; i++) {
      if (i > 0) rows.add(const _Hairline());
      rows.add(payments[i]);
    }
    return Container(
      padding: a.all(AuroraSpacing.space7),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PhaseLine(line: phaseLine, range: dateRange, onTap: onPhaseTap),
          SizedBox(height: a.of(AuroraSpacing.space4)),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: a.of(AuroraSpacing.space3),
            children: [
              Text(paidText, style: AuroraPeopleType.bigAmount),
              Text(
                ofText,
                style: AuroraType.body.copyWith(
                  color: AuroraColors.inkSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: a.of(AuroraSpacing.space4)),
          ProjdocBar(
            fraction: fraction,
            color: paidInFull ? AuroraColors.limeDeep : AuroraColors.cobalt,
          ),
          SizedBox(height: a.of(AuroraSpacing.space5)),
          if (rows.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: a.of(AuroraSpacing.space4),
              ),
              child: Text(ContractorsCopy.noPayments, style: AuroraType.meta),
            )
          else
            ...rows,
          SizedBox(height: a.of(AuroraSpacing.space5)),
          Row(
            children: [
              if (primaryLabel != null) ...[
                Expanded(
                  flex: AuroraPeopleSizes.primaryActionFlex,
                  child: primaryIsUndo
                      ? SecondaryButton(
                          label: primaryLabel!,
                          onPressed: onPrimary,
                          expand: true,
                        )
                      : PrimaryButton(
                          label: primaryLabel!,
                          onPressed: onPrimary,
                          expand: true,
                        ),
                ),
                SizedBox(width: a.of(AuroraSpacing.space4)),
              ],
              Expanded(
                flex: AuroraPeopleSizes.secondaryActionFlex,
                child: SecondaryButton(
                  label: ContractorsCopy.otherPayment,
                  onPressed: onOtherPayment,
                  expand: true,
                ),
              ),
            ],
          ),
          SizedBox(height: a.of(AuroraSpacing.space2)),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: GhostButton(
              label: ContractorsCopy.addPayment,
              onPressed: onAddPayment,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhaseLine extends StatelessWidget {
  const _PhaseLine({
    required this.line,
    required this.range,
    required this.onTap,
  });

  final String line;
  final String? range;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final content = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Icon(
          Icons.radio_button_checked,
          size: a.of(AuroraIconSizes.md),
          color: AuroraColors.cobalt,
        ),
        SizedBox(width: a.of(AuroraSpacing.space4)),
        Flexible(child: Text(line, style: AuroraPeopleType.itemTitle)),
        if (range != null) ...[
          SizedBox(width: a.of(AuroraSpacing.space3)),
          Flexible(
            child: Text(
              range!,
              textAlign: TextAlign.end,
              style: AuroraType.meta,
            ),
          ),
        ],
      ],
    );
    if (onTap == null) return content;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: line,
      enforceTouchTarget: true,
      child: content,
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) => const Divider(
    height: AuroraBorders.hairline,
    thickness: AuroraBorders.hairline,
    color: AuroraColors.inkBorder,
  );
}
