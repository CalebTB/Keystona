import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';

/// D10 (MxFailed): the generic reason in amber and "Try again", which rise
/// into place from below under the amber bar (a short translate up with a
/// fade; Reduce Motion fades only). Nothing from the server is shown (S8). The file and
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
    final animates = AuroraMotion.of(context).animates();
    final eased = _in.drive(CurveTween(curve: AuroraMotion.out));
    final row = Padding(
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
    );
    // Reduce Motion: a fade, and the height snaps.
    if (!animates) return FadeTransition(opacity: _in, child: row);
    // The space grows (nothing below jumps) while the row rises from the
    // bottom edge of that space, one row height, into place.
    return ClipRect(
      child: SizeTransition(
        sizeFactor: eased,
        axisAlignment: -1,
        child: FadeTransition(
          opacity: eased,
          child: SlideTransition(
            position: eased.drive(
              Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero),
            ),
            child: row,
          ),
        ),
      ),
    );
  }
}
