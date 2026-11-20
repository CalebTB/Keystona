import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_report_c.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../report_share_copy.dart';

/// The QR card: the code (once the link exists), what it is for, and
/// Save image / Print a sign.
class ShareQrPanel extends StatelessWidget {
  const ShareQrPanel({
    super.key,
    required this.link,
    required this.onSave,
    required this.onPrint,
  });

  /// The public link the QR opens; null before the first share.
  final Uri? link;
  final VoidCallback onSave;
  final VoidCallback onPrint;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final side = a.of(AuroraReportC.qrView);
    return Container(
      width: double.infinity,
      padding: a.all(AuroraSpacing.space8),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(color: AuroraColors.inkBorder),
      ),
      child: Column(
        children: [
          SizedBox.square(
            dimension: side,
            child: link == null
                ? Semantics(
                    label: ReportShareCopy.linkNotMadeYet,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        color: AuroraColors.inkDisabledFill,
                        borderRadius: AuroraRadius.md,
                      ),
                    ),
                  )
                : QrImageView(
                    data: link.toString(),
                    padding: EdgeInsets.all(a.of(AuroraReportC.qrQuiet)),
                    backgroundColor: AuroraColors.paper,
                    semanticsLabel: ReportShareCopy.wayQrTitle,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: AuroraColors.ink,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: AuroraColors.ink,
                    ),
                  ),
          ),
          SizedBox(height: a.of(AuroraSpacing.space4)),
          Text(
            link == null
                ? ReportShareCopy.linkNotMadeYet
                : ReportShareCopy.qrCaption,
            textAlign: TextAlign.center,
            style: AuroraType.rowTitle,
          ),
          SizedBox(height: a.of(AuroraSpacing.space4)),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: a.of(AuroraSpacing.space3),
            runSpacing: a.of(AuroraSpacing.space3),
            children: [
              SecondaryButton(
                label: ReportShareCopy.saveImage,
                onPressed: onSave,
              ),
              SecondaryButton(
                label: ReportShareCopy.printSign,
                onPressed: onPrint,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
