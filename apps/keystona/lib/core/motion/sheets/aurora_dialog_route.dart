import 'package:flutter/material.dart';

import '../../theme/aurora_motion.dart';
import '../emergency_motion_scope.dart';

/// Opens a dialog (B11): scales up from `dialogStartScale` while it fades in
/// over `dialog` on `out`, and leaves about 20% quicker on `inn`.
///
/// Reduce Motion crossfades over `fade` with no scale; Emergency cuts in zero
/// time (R6). Same barrier behaviour as `showDialog` (root navigator).
Future<T?> showAuroraDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  required Color barrierColor,
  bool barrierDismissible = true,
  String? barrierLabel,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final emergency =
      EmergencyMotionScope.isInside(context) || EmergencyMotionScope.active;
  final reduce = AuroraMotion.of(context).reduceMotion;
  final label =
      barrierLabel ??
      MaterialLocalizations.of(context).modalBarrierDismissLabel;
  return navigator.push(
    _AuroraDialogRoute<T>(
      pageBuilder: (ctx, _, _) => themes.wrap(
        Semantics(
          scopesRoute: true,
          explicitChildNodes: true,
          child: builder(ctx),
        ),
      ),
      barrierDismissible: barrierDismissible,
      barrierLabel: label,
      barrierColor: barrierColor,
      scale: !emergency && !reduce,
      inDuration: emergency
          ? Duration.zero
          : reduce
          ? AuroraMotion.fade
          : AuroraMotion.dialog,
      outDuration: emergency
          ? Duration.zero
          : reduce
          ? AuroraMotion.fade
          : AuroraMotion.dialogOut,
    ),
  );
}

/// The dialog at rest.
const double _restScale = 1;

class _AuroraDialogRoute<T> extends RawDialogRoute<T> {
  _AuroraDialogRoute({
    required super.pageBuilder,
    required super.barrierDismissible,
    required super.barrierLabel,
    required super.barrierColor,
    required this.scale,
    required this.inDuration,
    required this.outDuration,
  }) : super(
         transitionDuration: inDuration,
         transitionBuilder: (context, animation, _, child) {
           final curved = CurvedAnimation(
             parent: animation,
             curve: AuroraMotion.out,
             reverseCurve: AuroraMotion.inn,
           );
           final faded = FadeTransition(opacity: curved, child: child);
           if (!scale) return faded;
           return ScaleTransition(
             scale: Tween<double>(
               begin: AuroraMotion.dialogStartScale,
               end: _restScale,
             ).animate(curved),
             child: faded,
           );
         },
       );

  final bool scale;
  final Duration inDuration;
  final Duration outDuration;

  @override
  Duration get reverseTransitionDuration => outDuration;
}
