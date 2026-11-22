import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_row_transition.dart';

/// D10 (MxFailed): the generic reason in amber and "Try again", which slides
/// in under the amber bar. Nothing from the server is shown (S8). The file and
/// every field stay where they are; Try again saves again in place.
class UploadFailedRow extends StatefulWidget {
  const UploadFailedRow({super.key, required this.onRetry});

  final VoidCallback onRetry;

  static const String reason = 'Couldn’t upload. Check your connection.';
  static const String retryLabel = 'Try again';

  @override
  State<UploadFailedRow> createState() => _UploadFailedRowState();
}

class _UploadFailedRowState extends State<UploadFailedRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(
    vsync: this,
    duration: AuroraMotion.row,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _in.forward();
    });
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraRowEnter(
      animation: _in,
      child: Padding(
        padding: a.symmetric(
          horizontal: AuroraSpacing.screenPadH,
          vertical: AuroraSpacing.space4,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                UploadFailedRow.reason,
                style: AuroraType.bodySm.copyWith(
                  color: AuroraColors.amberDeep,
                  fontWeight: AuroraMotionUpload.failedReasonWeight,
                ),
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space4)),
            PrimaryButton(
              label: UploadFailedRow.retryLabel,
              onPressed: widget.onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
