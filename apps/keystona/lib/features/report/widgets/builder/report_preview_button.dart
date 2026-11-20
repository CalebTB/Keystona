import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_report_b.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';

/// The full-width cobalt "Preview · 3 pages" button with an eye.
class ReportPreviewButton extends StatelessWidget {
  const ReportPreviewButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onPressed,
      semanticLabel: label,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraSizes.buttonHeightLg),
          minWidth: double.infinity,
        ),
        padding: a.symmetric(horizontal: AuroraSpacing.pillH),
        decoration: const BoxDecoration(
          color: AuroraColors.cobalt,
          borderRadius: AuroraRadius.full,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: a.of(AuroraSpacing.space3),
          children: [
            Icon(
              CupertinoIcons.eye,
              size: a.of(AuroraReportBSizes.previewIcon),
              color: AuroraColors.paper,
            ),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AuroraType.button.copyWith(color: AuroraColors.paper),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
