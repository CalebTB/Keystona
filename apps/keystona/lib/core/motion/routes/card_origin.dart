import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../theme/aurora_motion.dart';

/// B2: where a tapped card sits, passed as go_router `extra` so the detail
/// page can grow out of it.
@immutable
class CardOrigin {
  const CardOrigin(this.rect);

  /// The card's rect in global (screen) coordinates.
  final Rect rect;

  /// The rect of the card that was tapped last inside a [CardOriginProbe], or
  /// null when it cannot be found (then the route behaves like B1).
  static CardOrigin? fromLastTap(BuildContext context) {
    final down = CardOriginProbe._lastDown;
    if (down == null) return null;
    final view = View.maybeOf(context);
    if (view == null) return null;
    final screen = MediaQuery.sizeOf(context);
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(result, down, view.viewId);
    for (final entry in result.path) {
      final target = entry.target;
      if (target is! RenderBox || !target.hasSize || !target.attached) continue;
      if (target.size.width <
          screen.width * AuroraMotion.cardMinWidthFraction) {
        continue;
      }
      if (target.size.width >= screen.width &&
          target.size.height >= screen.height) {
        break;
      }
      return CardOrigin(target.localToGlobal(Offset.zero) & target.size);
    }
    return null;
  }
}

/// Remembers where the last pointer went down below it, so a tap handler that
/// only gets an id can still find the card ([CardOrigin.fromLastTap]).
class CardOriginProbe extends StatelessWidget {
  const CardOriginProbe({super.key, required this.child});

  final Widget child;

  static Offset? _lastDown;

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (PointerDownEvent e) => _lastDown = e.position,
    child: child,
  );
}
