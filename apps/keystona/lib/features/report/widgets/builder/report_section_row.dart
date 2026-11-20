import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_report_b.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../../core/widgets/aurora/aurora_toggle_row.dart';
import '../../report_builder_copy.dart';

/// One row of "What's in it": title, grey sub, the page count (or OFF) and a
/// cobalt switch at the right edge. [onChoose] adds the cobalt link under the
/// sub (only while the row is on).
class ReportSectionRow extends StatelessWidget {
  const ReportSectionRow({
    super.key,
    required this.title,
    required this.sub,
    required this.pages,
    required this.on,
    required this.onChanged,
    this.chooseLabel,
    this.onChoose,
  });

  final String title;
  final String sub;
  final int pages;
  final bool on;
  final ValueChanged<bool> onChanged;
  final String? chooseLabel;
  final VoidCallback? onChoose;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final titleColor = on ? AuroraColors.ink : AuroraColors.inkHelper;
    return Container(
      constraints: BoxConstraints(
        minHeight: a.minControl(AuroraReportBSizes.rowMinHeight),
      ),
      padding: a.symmetric(
        horizontal: AuroraSpacing.space6,
        vertical: AuroraSpacing.space4,
      ),
      child: Row(
        spacing: a.of(AuroraSpacing.space5),
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: a.of(AuroraSpacing.space1),
              children: [
                Text(
                  title,
                  style: AuroraReportBType.rowTitle.copyWith(color: titleColor),
                ),
                Text(
                  sub,
                  style: AuroraReportBType.cardSub.copyWith(
                    color: on
                        ? AuroraColors.inkSecondary
                        : AuroraColors.inkHelper,
                  ),
                ),
                if (on && onChoose != null && chooseLabel != null)
                  AuroraPressable(
                    onTap: onChoose,
                    enforceTouchTarget: true,
                    child: Text(
                      chooseLabel!,
                      style: AuroraReportBType.chooseLink,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            on ? ReportBuilderCopy.pages(pages) : ReportBuilderCopy.off,
            textAlign: TextAlign.end,
            style: AuroraType.meta,
          ),
          AuroraSwitch(value: on, onChanged: onChanged, semanticLabel: title),
        ],
      ),
    );
  }
}
