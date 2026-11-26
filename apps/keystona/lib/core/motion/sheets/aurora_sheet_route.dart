import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../theme/aurora_motion.dart';
import '../emergency_motion_scope.dart';
import 'sheet_depth.dart';

/// How a sheet moves (R6, R8).
enum SheetMotion {
  /// Rises over `sheetIn`, drops over `sheetOut`, the page behind sinks.
  full,

  /// Reduce Motion: crossfade over `fade`, nothing slides or sinks. Dragging
  /// still tracks the finger.
  fade,

  /// Emergency: opens and closes in zero time, no sink.
  none,
}

/// Opens an Aurora sheet (B3): `sheetIn` on `out`, `sheetOut` on `inn`, the
/// page behind sinks, a drag follows the finger and a release that settles
/// the sheet back open runs on `AuroraMotion.spring` with the release
/// velocity (O4: spring for gestures, `out` for programmatic opens).
///
/// The sheet stays on the opener's navigator, so every existing caller keeps
/// dismissing it the way it does today. Sheets open on the root navigator,
/// above the tab shell, so the page behind (tab bar included) sinks while the
/// sheet stays full size. Dismiss with the SHEET's own context, or with
/// `Navigator.of(context, rootNavigator: true)` from the opener.
Future<T?> showAuroraSheetRoute<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  Color? backgroundColor,
  Color? barrierColor,
  ShapeBorder? shape,
  BoxConstraints? constraints,
  bool isDismissible = true,
  bool enableDrag = true,
}) {
  // Every sheet opens on the root navigator, above the tab shell, so the
  // sink scales the page behind and never the sheet itself.
  final navigator = Navigator.of(context, rootNavigator: true);
  final localizations = MaterialLocalizations.of(context);
  final motion = AuroraMotion.of(context);
  final mode =
      EmergencyMotionScope.isInside(context) || EmergencyMotionScope.active
      ? SheetMotion.none
      : motion.reduceMotion
      ? SheetMotion.fade
      : SheetMotion.full;
  return navigator.push(
    AuroraSheetRoute<T>(
      builder: builder,
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      sheetMotion: mode,
      sinksPage: true,
      label: localizations.scrimLabel,
      backgroundColor: backgroundColor,
      scrim: barrierColor,
      shape: shape,
      constraints: constraints,
      dismissible: isDismissible,
      enableDrag: enableDrag,
    ),
  );
}

/// The sheet's controller. Opening and closing run on the curves as usual;
/// only [fling], which `BottomSheet` calls when a drag is released, is a
/// spring (O4). A fling towards closed is left to the route's own pop.
@visibleForTesting
class AuroraSheetController extends AnimationController {
  AuroraSheetController({
    required super.vsync,
    super.duration,
    super.reverseDuration,
    super.debugLabel,
  });

  @override
  TickerFuture fling({
    double velocity = 1.0,
    SpringDescription? springDescription,
    AnimationBehavior? animationBehavior,
  }) {
    if (velocity < 0) {
      return super.fling(
        velocity: velocity,
        springDescription: springDescription,
        animationBehavior: animationBehavior,
      );
    }
    return animateWith(
      SpringSimulation(AuroraMotion.spring, value, upperBound, velocity),
    );
  }
}

/// The route behind [showAuroraSheetRoute].
class AuroraSheetRoute<T> extends PopupRoute<T> {
  AuroraSheetRoute({
    required this.builder,
    required this.sheetMotion,
    required this.label,
    this.sinksPage = true,
    this.capturedThemes,
    this.backgroundColor,
    this.scrim,
    this.shape,
    this.constraints,
    this.dismissible = true,
    this.enableDrag = true,
  });

  final WidgetBuilder builder;
  final CapturedThemes? capturedThemes;
  final SheetMotion sheetMotion;

  /// False when the route sits inside the scaled page (nested navigator).
  final bool sinksPage;
  final String label;
  final Color? backgroundColor;
  final Color? scrim;
  final ShapeBorder? shape;
  final BoxConstraints? constraints;
  final bool dismissible;
  final bool enableDrag;

  bool _dragging = false;

  @override
  Duration get transitionDuration => switch (sheetMotion) {
    SheetMotion.full => AuroraMotion.sheetIn,
    SheetMotion.fade => AuroraMotion.fade,
    SheetMotion.none => Duration.zero,
  };

  @override
  Duration get reverseTransitionDuration => switch (sheetMotion) {
    SheetMotion.full => AuroraMotion.sheetOut,
    SheetMotion.fade => AuroraMotion.fade,
    SheetMotion.none => Duration.zero,
  };

  @override
  AnimationController createAnimationController() =>
      sheetMotion == SheetMotion.full
      ? AuroraSheetController(
          duration: transitionDuration,
          reverseDuration: reverseTransitionDuration,
          debugLabel: debugLabel,
          vsync: navigator!,
        )
      : super.createAnimationController();

  @override
  bool get barrierDismissible => dismissible;

  @override
  Color? get barrierColor => scrim;

  @override
  String? get barrierLabel => label;

  /// 0 = fully below the screen, 1 = fully risen. A drag uses the raw value so
  /// the sheet stays under the finger; programmatic motion uses the curves.
  double get position {
    final v = controller?.value ?? 1.0;
    if (_dragging) return v;
    if (sheetMotion != SheetMotion.full) return 1;
    return controller!.status == AnimationStatus.reverse
        ? 1 - AuroraMotion.inn.transform(1 - v)
        : AuroraMotion.out.transform(v);
  }

  void _sync() {
    if (sinksPage) SheetDepth.set(this, position);
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed) {
      _dragging = false;
      _sync();
    }
  }

  @override
  void install() {
    super.install();
    if (sheetMotion == SheetMotion.full) {
      controller!.addListener(_sync);
      controller!.addStatusListener(_onStatus);
    }
  }

  @override
  void dispose() {
    controller?.removeListener(_sync);
    controller?.removeStatusListener(_onStatus);
    SheetDepth.remove(this);
    super.dispose();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final sheet = AnimatedBuilder(
      animation: controller!,
      child: BottomSheet(
        animationController: controller,
        enableDrag: enableDrag,
        backgroundColor: backgroundColor,
        shape: shape,
        onClosing: () {
          if (isCurrent) navigator?.pop();
        },
        onDragStart: (_) => _dragging = true,
        builder: builder,
      ),
      builder: (context, child) {
        final fading = sheetMotion == SheetMotion.fade && !_dragging;
        return Opacity(
          opacity: fading ? controller!.value : 1,
          child: FractionalTranslation(
            translation: Offset(0, 1 - position),
            child: child,
          ),
        );
      },
    );
    final page = Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: constraints ?? const BoxConstraints(),
          child: SizedBox(width: double.infinity, child: sheet),
        ),
      ),
    );
    return capturedThemes?.wrap(page) ?? page;
  }
}
