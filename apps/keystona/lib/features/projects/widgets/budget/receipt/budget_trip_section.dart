import 'package:flutter/cupertino.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_motion.dart';
import '../../../../../core/theme/aurora_projects_budget.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_sizes.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/theme/aurora_typography.dart';
import '../../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../../../core/widgets/aurora/aurora_row_transition.dart';
import '../../../budget_format.dart';
import '../../../models/project_budget_item.dart';
import 'budget_receipt_line.dart';
import 'budget_receipt_model.dart';

/// One store trip: "AUG 10 · ACE SUPPLY", its total, line count and receipt
/// state, and (open) its lines with a rule down the left.
class BudgetTripSection extends StatelessWidget {
  const BudgetTripSection({
    super.key,
    required this.view,
    required this.open,
    required this.onToggle,
    required this.onEditLine,
    this.enterLineId,
  });

  final ReceiptTripView view;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<ProjectBudgetItem> onEditLine;

  /// The line that was just added: it grows in and flashes lime (B4).
  final String? enterLineId;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final g = view.group;
    final title =
        '${BudgetFormat.dayUpper(g.date)}${g.vendor.isEmpty ? '' : ' · ${g.vendor.toUpperCase()}'}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraPressable(
          onTap: onToggle,
          selected: open,
          semanticLabel: '$title, ${BudgetFormat.money2(g.total)}',
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: AuroraSizes.minTouch),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AuroraType.sectionTitle,
                      ),
                      SizedBox(height: a.of(AuroraSpacing.space1)),
                      Text(view.meta, style: AuroraType.meta),
                    ],
                  ),
                ),
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.only(left: a.of(AuroraSpacing.space4)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          BudgetFormat.money2(g.total),
                          style: AuroraBudgetType.lineAmount,
                        ),
                        AnimatedRotation(
                          turns: open ? 0.5 : 0,
                          duration: AuroraMotion.of(
                            context,
                          ).jump(AuroraMotion.standard),
                          curve: AuroraMotion.out,
                          child: Icon(
                            CupertinoIcons.chevron_down,
                            size: a.of(AuroraBudgetSizes.chevron),
                            color: AuroraColors.inkSubtle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (open)
          Padding(
            padding: EdgeInsets.only(
              top: a.of(AuroraSpacing.space3),
              left: a.of(AuroraSpacing.space3),
            ),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: AuroraColors.inkBorderStrong,
                    width: AuroraBorders.regular,
                  ),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.only(left: a.of(AuroraSpacing.space5)),
                child: Column(
                  children: [
                    for (final line in view.lines)
                      AuroraRowEnterOnce(
                        key: ValueKey<String>(line.id),
                        active: line.id == enterLineId,
                        child: BudgetReceiptLine(
                          item: line,
                          onTap: () => onEditLine(line),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
