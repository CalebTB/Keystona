import 'package:flutter/material.dart';

import '../../../../core/widgets/aurora/aurora_sheet.dart';
import '../../project_share_copy.dart';
import 'project_share_args.dart';
import 'project_share_body.dart';

/// 5.24: the sheet over a finished project. Three ways to share it: a
/// one-page link, the before / after picture, or its place in the Home
/// History Report.
abstract final class ProjectShareSheet {
  static Future<void> show(BuildContext context, ProjectShareArgs args) =>
      AuroraSheet.show<void>(
        context,
        title: ProjectShareCopy.title,
        height: AuroraSheetHeight.extra,
        child: ProjectShareBody(args: args),
      );
}
