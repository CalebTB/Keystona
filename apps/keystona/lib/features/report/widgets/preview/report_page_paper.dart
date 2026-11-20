import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_report_c.dart';

/// One PDF page drawn as a sheet of paper on the desk. The picture is the
/// rasterised page of the exact file that gets shared.
class ReportPagePaper extends StatelessWidget {
  const ReportPagePaper({super.key, required this.image, required this.label});

  final Uint8List image;

  /// Spoken label, e.g. "Page 1 of 3".
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    child: AspectRatio(
      aspectRatio: AuroraReportC.pageAspect,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AuroraColors.paper,
          boxShadow: [
            BoxShadow(
              color: AuroraReportC.pageShadow,
              blurRadius: AuroraReportC.pageShadowBlur,
              offset: Offset(0, AuroraReportC.pageShadowDy),
            ),
          ],
        ),
        child: Image.memory(
          image,
          fit: BoxFit.fill,
          gaplessPlayback: true,
          excludeFromSemantics: true,
        ),
      ),
    ),
  );
}
