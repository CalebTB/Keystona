import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_docs_b.dart';
import '../../../../core/theme/aurora_scale.dart';

/// Thin cobalt bar under the header while the file uploads.
class UploadProgressBar extends StatelessWidget {
  const UploadProgressBar({
    super.key,
    required this.progress,
    this.failed = false,
  });

  /// 0.0 to 1.0.
  final double progress;

  /// D10: the upload failed; the bar stays where it stopped, in amber.
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Semantics(
      label: failed ? 'Upload failed' : 'Saving',
      value: NumberFormat.percentPattern().format(progress),
      child: LinearProgressIndicator(
        value: progress,
        minHeight: a.of(AuroraUploadSizes.progressHeight),
        color: failed ? AuroraColors.amber : AuroraColors.cobalt,
        backgroundColor: AuroraColors.inkBorder,
      ),
    );
  }
}
