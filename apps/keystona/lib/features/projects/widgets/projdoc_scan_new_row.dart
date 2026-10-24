import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../project_documents_copy.dart';
import 'projdoc_dashed_box.dart';

/// "Scan or upload something new": a dashed box that opens the Docs add flow.
class ProjdocScanNewRow extends StatelessWidget {
  const ProjdocScanNewRow({super.key, required this.onTap, this.busy = false});

  final VoidCallback? onTap;

  /// The flow is running: the row shows it and ignores taps.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: busy ? null : onTap,
      semanticLabel: ProjectDocumentsCopy.scanNew,
      child: ProjdocDashedBox(
        child: Padding(
          padding: a.all(AuroraSpacing.space7),
          child: Row(
            children: [
              Icon(
                Icons.photo_camera_outlined,
                size: a.of(AuroraIconSizes.xl),
                color: AuroraColors.cobalt,
              ),
              SizedBox(width: a.of(AuroraSpacing.space6)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ProjectDocumentsCopy.scanNew,
                      style: AuroraType.bodyLg.copyWith(
                        color: AuroraColors.cobalt,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(ProjectDocumentsCopy.scanNewNote, style: AuroraType.meta),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
