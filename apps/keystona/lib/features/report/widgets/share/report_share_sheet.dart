import 'package:flutter/material.dart';

import '../../../../core/widgets/aurora/aurora_sheet.dart';
import '../../models/report_config.dart';
import '../../report_share_copy.dart';
import 'report_share_body.dart';

/// "Share the report" (kit ReportShare 6.14): a sheet over the Preview with
/// three ways to hand the report over.
abstract final class ReportShareSheet {
  static Future<void> show(
    BuildContext context, {
    required String propertyId,
    required ReportConfig config,
  }) => AuroraSheet.show<void>(
    context,
    title: ReportShareCopy.sheetTitle,
    height: AuroraSheetHeight.extra,
    child: ReportShareBody(propertyId: propertyId, config: config),
  );
}
