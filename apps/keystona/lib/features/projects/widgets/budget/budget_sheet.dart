import 'package:flutter/material.dart';

import '../../../../core/motion/sheets/aurora_sheet_route.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_sheet.dart';

/// A tall sheet for the budget forms. Like `AuroraSheet` (22 pt top corners,
/// scrim, grabber) but the body is the caller's whole column, so the
/// Cancel / Save header stays pinned while the form scrolls.
abstract final class BudgetSheet {
  /// Opens the sheet over [context]. [builder] gets the sheet's own context:
  /// pop with it (the nearest navigator), never with the opener's.
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget Function(BuildContext sheetContext) builder,
  }) {
    return showAuroraSheetRoute<T>(
      context,
      backgroundColor: AuroraColors.paper,
      barrierColor: AuroraColors.scrim,
      shape: const RoundedRectangleBorder(borderRadius: AuroraRadius.sheetTop),
      constraints: BoxConstraints(maxWidth: context.aurora.contentMaxWidth),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SizedBox(
          height: AuroraSheetHeight.extra.resolve(sheetContext),
          child: Column(
            children: [
              const _Grabber(),
              Expanded(child: builder(sheetContext)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: a.of(AuroraSpacing.space3)),
      child: Container(
        width: a.of(AuroraSizes.grabberWidth),
        height: a.of(AuroraSizes.grabberHeight),
        decoration: const BoxDecoration(
          color: AuroraColors.inkBorderStrong,
          borderRadius: AuroraRadius.full,
        ),
      ),
    );
  }
}
