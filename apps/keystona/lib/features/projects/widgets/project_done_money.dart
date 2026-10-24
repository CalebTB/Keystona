import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../presenters/project_done_view.dart';
import '../presenters/project_tone.dart';
import '../projects_copy.dart';
import 'project_budget_bar.dart';
import 'project_section_label.dart';

/// "WHERE THE MONEY WENT": the top spending categories with a small bar.
class ProjectDoneMoney extends StatelessWidget {
  const ProjectDoneMoney({
    super.key,
    required this.rows,
    required this.onFullBudget,
  });

  final List<DoneMoneyRow> rows;
  final VoidCallback onFullBudget;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProjectSectionLabel(
          ProjectsCopy.moneyEyebrow,
          trailing: AuroraPressable(
            onTap: onFullBudget,
            enforceTouchTarget: true,
            semanticLabel: ProjectsCopy.fullBudget,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                ProjectsCopy.fullBudget,
                style: AuroraProjectType.link,
              ),
            ),
          ),
        ),
        if (rows.isNotEmpty) ...[
          SizedBox(height: a.of(AuroraSpacing.space3)),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: a.of(AuroraSpacing.space6),
              vertical: a.of(AuroraSpacing.space1),
            ),
            decoration: BoxDecoration(
              borderRadius: AuroraRadius.xl,
              border: Border.all(
                color: AuroraColors.inkBorder,
                width: AuroraBorders.regular,
              ),
            ),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: AuroraBorders.hairline,
                      thickness: AuroraBorders.hairline,
                      color: AuroraColors.inkBorder,
                    ),
                  _MoneyRow(row: rows[i]),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({required this.row});

  final DoneMoneyRow row;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final fraction = row.fraction;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: a.of(AuroraSpacing.space4)),
      child: Row(
        children: [
          Expanded(
            child: Text(
              row.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AuroraProjectType.listTitle,
            ),
          ),
          if (fraction != null) ...[
            SizedBox(width: a.of(AuroraSpacing.space5)),
            SizedBox(
              width: a.of(AuroraProjectSizes.moneyBarWidth),
              child: ProjectBudgetBar(
                fraction: fraction,
                color: ProjectTone.fill(row.tone),
                height: AuroraProjectSizes.barHeightLg,
              ),
            ),
          ],
          SizedBox(width: a.of(AuroraSpacing.space5)),
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: a.of(AuroraProjectSizes.moneyAmountMin),
            ),
            child: Text(
              row.amountText,
              textAlign: TextAlign.right,
              style: AuroraProjectType.listAmount,
            ),
          ),
        ],
      ),
    );
  }
}
