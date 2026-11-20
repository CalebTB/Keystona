import 'package:flutter/material.dart';

import '../../../core/motion/sheets/aurora_sheet_route.dart';

import '../../../core/theme/aurora_breakpoints.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';

/// Opens a form sheet on the nearest navigator. The [builder] gets the
/// SHEET's own context: dismiss with `Navigator.of(sheetContext).pop(...)`,
/// never with the opener's context.
abstract final class ProjdocSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget Function(BuildContext sheetContext) builder,
    AuroraSheetHeight height = AuroraSheetHeight.extra,
  }) {
    return showAuroraSheetRoute<T>(
      context,
      backgroundColor: AuroraColors.paper,
      barrierColor: AuroraColors.scrim,
      constraints: AuroraBreakpoints.isTablet(context)
          ? const BoxConstraints(
              maxWidth: AuroraBreakpoints.tabletSheetMaxWidth,
            )
          : null,
      shape: RoundedRectangleBorder(
        borderRadius: AuroraSheet.topRadius(context),
      ),
      builder: (sheetContext) => SizedBox(
        height: height.resolve(sheetContext),
        child: builder(sheetContext),
      ),
    );
  }
}
