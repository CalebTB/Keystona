import 'package:flutter/widgets.dart';

/// Marks a subtree as Emergency: no motion and no haptics (R6).
///
/// Every `/emergency/**` route wraps its screen in this. [AuroraHaptics] does
/// nothing under it. Sheets and dialogs open on the navigator, outside this
/// subtree, so the scope also counts itself while mounted
/// ([EmergencyMotionScope.active]) and haptics stay silent for those too.
class EmergencyMotionScope extends StatefulWidget {
  const EmergencyMotionScope({super.key, required this.child});

  final Widget child;

  static int _mounted = 0;

  /// True while any Emergency screen is on the navigator stack.
  static bool get active => _mounted > 0;

  /// True when [context] is inside an Emergency screen.
  static bool isInside(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_EmergencyMarker>() != null;

  /// For `showModalBottomSheet(sheetAnimationStyle: ...)`: no animation when
  /// [context] is inside Emergency (R6), the platform default elsewhere.
  static AnimationStyle? sheetAnimationStyle(BuildContext context) =>
      isInside(context) ? AnimationStyle.noAnimation : null;

  @override
  State<EmergencyMotionScope> createState() => _EmergencyMotionScopeState();
}

class _EmergencyMotionScopeState extends State<EmergencyMotionScope> {
  @override
  void initState() {
    super.initState();
    EmergencyMotionScope._mounted++;
  }

  @override
  void dispose() {
    EmergencyMotionScope._mounted--;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _EmergencyMarker(child: widget.child);
}

class _EmergencyMarker extends InheritedWidget {
  const _EmergencyMarker({required super.child});

  @override
  bool updateShouldNotify(_EmergencyMarker old) => false;
}
