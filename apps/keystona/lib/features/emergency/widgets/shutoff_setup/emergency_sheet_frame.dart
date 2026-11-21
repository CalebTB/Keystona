import 'package:flutter/material.dart';

import '../../../../core/motion/emergency_motion_scope.dart';
import '../../../../core/theme/aurora_breakpoints.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../../core/widgets/aurora/aurora_sheet.dart';
import '../../shutoff_copy.dart';

/// The chrome of the Setup and Local sheets: grabber, a header of
/// `Cancel | title | action` and a scrolling body. Unlike `AuroraSheet.show`
/// the action can switch between disabled and enabled while the form is
/// edited ("Mark as ready" stays grey until WHERE IS IT is filled).
///
/// The frame dismisses with its own context, never the root navigator's.
class EmergencySheetFrame extends StatelessWidget {
  const EmergencySheetFrame({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.onAction,
    required this.child,
    this.busy = false,
    this.status = SaveStatus.idle,
  });

  final String title;
  final String actionLabel;

  /// Null keeps the action grey and inert.
  final VoidCallback? onAction;
  final bool busy;
  final SaveStatus status;
  final Widget child;

  /// Shows [builder] in a tall sheet that rises above the keyboard.
  static Future<T?> present<T>(BuildContext context, WidgetBuilder builder) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      // R6: an Emergency screen's sheets hard cut too.
      sheetAnimationStyle: EmergencyMotionScope.sheetAnimationStyle(context),
      backgroundColor: AuroraColors.paper,
      barrierColor: AuroraColors.scrim,
      constraints: AuroraBreakpoints.isTablet(context)
          ? const BoxConstraints(
              maxWidth: AuroraBreakpoints.tabletSheetMaxWidth,
            )
          : null,
      shape: const RoundedRectangleBorder(borderRadius: AuroraRadius.sheetTop),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SizedBox(
          height: AuroraSheetHeight.extra.resolve(sheetContext),
          child: builder(sheetContext),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      children: [
        Container(
          margin: EdgeInsets.only(top: a.of(AuroraSpacing.space3)),
          width: AuroraSizes.grabberWidth,
          height: AuroraSizes.grabberHeight,
          decoration: const BoxDecoration(
            color: AuroraColors.inkBorderStrong,
            borderRadius: AuroraRadius.bar,
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            a.of(AuroraSpacing.screenPadH),
            a.of(AuroraSpacing.space2),
            a.of(AuroraSpacing.screenPadH),
            a.of(AuroraSpacing.space4),
          ),
          child: _Header(
            title: title,
            actionLabel: actionLabel,
            onAction: onAction,
            busy: busy,
            status: status,
          ),
        ),
        const Divider(
          height: AuroraBorders.hairline,
          thickness: AuroraBorders.hairline,
          color: AuroraColors.inkBorder,
        ),
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              a.of(AuroraSpacing.screenPadH),
              a.of(AuroraSpacing.space8),
              a.of(AuroraSpacing.screenPadH),
              a.of(AuroraSpacing.space10) +
                  MediaQuery.paddingOf(context).bottom,
            ),
            child: child,
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.actionLabel,
    required this.onAction,
    required this.busy,
    required this.status,
  });

  final String title;
  final String actionLabel;
  final VoidCallback? onAction;
  final bool busy;
  final SaveStatus status;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AuroraPressable(
                onTap: busy ? null : () => Navigator.of(context).pop(),
                semanticLabel: ShutoffCopy.cancel,
                enforceTouchTarget: true,
                child: Text(ShutoffCopy.cancel, style: AuroraType.cancel),
              ),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: constraints.maxWidth * AuroraSizes.sheetTitleFraction,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: a.of(AuroraSpacing.space3),
              ),
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: AuroraType.sheetTitle,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SaveButton(
                label: actionLabel,
                onPressed: onAction,
                status: busy && status == SaveStatus.idle
                    ? SaveStatus.saving
                    : status,
                compact: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Scrolls the first field of the [Form] under [formContext] that shows an
/// error into view. Emergency: outline and help only, never a shake.
void revealFirstFormError(BuildContext formContext) {
  Element? hit;
  void visit(Element e) {
    if (hit != null) return;
    final state = e is StatefulElement ? e.state : null;
    if (state is FormFieldState && state.hasError) {
      hit = e;
      return;
    }
    e.visitChildren(visit);
  }

  (formContext as Element).visitChildren(visit);
  final field = hit;
  if (field == null) return;
  Scrollable.ensureVisible(
    field,
    curve: AuroraMotion.out,
    duration: EmergencyMotionScope.isInside(formContext)
        ? Duration.zero
        : AuroraMotion.of(formContext).jump(AuroraMotion.fade),
  );
}
