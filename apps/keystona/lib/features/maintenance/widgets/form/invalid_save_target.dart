import 'package:flutter/widgets.dart';

import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/widgets/aurora/aurora_shake.dart';

/// One field that can be invalid when Save is tapped (A6). Own it in `State`
/// and call [dispose] there.
class InvalidSaveSlot {
  final GlobalKey key = GlobalKey();
  final AuroraShakeController shake = AuroraShakeController();

  /// Scrolls the field into view (a jump under Reduce Motion), then shakes it.
  void reveal(BuildContext context) {
    final target = key.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: AuroraMotion.of(context).jump(AuroraMotion.fade),
        curve: AuroraMotion.out,
      );
    }
    shake.shake();
  }

  void dispose() => shake.dispose();
}

/// Wraps a field that can be invalid so [InvalidSaveSlot.reveal] can find and
/// shake it.
class InvalidSaveTarget extends StatelessWidget {
  const InvalidSaveTarget({super.key, required this.slot, required this.child});

  final InvalidSaveSlot slot;
  final Widget child;

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    key: slot.key,
    child: AuroraShake(controller: slot.shake, child: child),
  );
}
