import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_report_c.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../report_share_copy.dart';

/// "Edit" top left, "Preview" and `FOR BUYERS · 3 PAGES` centred.
class ReportPreviewTopBar extends StatelessWidget {
  const ReportPreviewTopBar({
    super.key,
    required this.subtitle,
    required this.onEdit,
  });

  /// Shown under the title; null while the report is still being built.
  final String? subtitle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AuroraColors.paper,
        border: Border(
          bottom: BorderSide(
            color: AuroraColors.inkBorder,
            width: AuroraBorders.hairline,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: a.symmetric(
            horizontal: AuroraSpacing.space5,
            vertical: AuroraSpacing.space3,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: a.minControl(AuroraReportC.topBarMinHeight),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AuroraPressable(
                      onTap: onEdit,
                      semanticLabel: ReportShareCopy.edit,
                      enforceTouchTarget: true,
                      child: Padding(
                        padding: a.symmetric(horizontal: AuroraSpacing.space1),
                        child: Text(
                          ReportShareCopy.edit,
                          style: AuroraType.button.copyWith(
                            color: AuroraColors.cobalt,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Flexible(
                  flex: 2,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ReportShareCopy.previewTitle,
                        style: AuroraType.sheetTitle,
                        textAlign: TextAlign.center,
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: AuroraType.meta,
                          textAlign: TextAlign.center,
                        ),
                    ],
                  ),
                ),
                const Expanded(child: SizedBox.shrink()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
