import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../report_share_copy.dart';

/// "Change" and "Share the report", pinned under the pages.
class ReportPreviewBottomBar extends StatelessWidget {
  const ReportPreviewBottomBar({
    super.key,
    required this.onChange,
    required this.onShare,
  });

  final VoidCallback onChange;

  /// Null while the report is still being built (the button shows disabled).
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AuroraColors.paper,
        border: Border(
          top: BorderSide(
            color: AuroraColors.inkBorder,
            width: AuroraBorders.hairline,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: a.symmetric(
            horizontal: AuroraSpacing.space7,
            vertical: AuroraSpacing.space5,
          ),
          child: Row(
            children: [
              Flexible(
                child: SecondaryButton(
                  label: ReportShareCopy.change,
                  onPressed: onChange,
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space3)),
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  label: ReportShareCopy.shareReport,
                  onPressed: onShare,
                  expand: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
