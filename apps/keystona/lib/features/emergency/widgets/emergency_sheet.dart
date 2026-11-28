import 'package:flutter/material.dart';

import '../../../core/motion/emergency_motion_scope.dart';
import '../../../core/motion/sheets/aurora_sheet_route.dart';
import '../../../core/theme/aurora_breakpoints.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_motion.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';

/// Opens an Emergency form sheet on the ROOT navigator, above the tab shell.
///
/// The sheet is capped below the status bar: iOS turns a tap in the status bar
/// into scroll-to-top, so a header drawn there never receives its taps.
/// Hard-cuts inside Emergency (R6, see `showAuroraSheetRoute`). Pop with the
/// builder's own context.
Future<T?> showEmergencySheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  AuroraSheetHeight height = AuroraSheetHeight.extra,
}) {
  return showAuroraSheetRoute<T>(
    context,
    backgroundColor: AuroraColors.paper,
    barrierColor: AuroraColors.scrim,
    constraints: AuroraBreakpoints.isTablet(context)
        ? const BoxConstraints(maxWidth: AuroraBreakpoints.tabletSheetMaxWidth)
        : null,
    shape: const RoundedRectangleBorder(borderRadius: AuroraRadius.sheetTop),
    builder: (sheetContext) {
      final media = MediaQuery.of(sheetContext);
      final room = media.size.height - media.padding.top;
      final wanted = height.resolve(sheetContext);
      return Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: SizedBox(
          height: wanted < room ? wanted : room,
          child: builder(sheetContext),
        ),
      );
    },
  );
}

/// Scrolls [field] into view. Inside Emergency (a screen or a sheet opened from
/// one) it jumps (R6); elsewhere it eases, and snaps under Reduce Motion.
void revealEmergencyField(BuildContext context, BuildContext field) {
  final still =
      EmergencyMotionScope.isInside(context) || EmergencyMotionScope.active;
  Scrollable.ensureVisible(
    field,
    curve: AuroraMotion.out,
    duration: still
        ? Duration.zero
        : AuroraMotion.of(context).jump(AuroraMotion.fade),
  );
}
