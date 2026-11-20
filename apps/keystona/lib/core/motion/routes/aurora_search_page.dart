import 'package:flutter/widgets.dart';

import '../../theme/aurora_motion.dart';
import '../../theme/aurora_scale.dart';
import 'aurora_flat_route.dart';

/// B7: the search takeover. The page fades in over [AuroraMotion.search]
/// while its content rises slightly; reverse on pop. Reduce Motion: a plain
/// crossfade.
class AuroraSearchPage<T> extends Page<T> {
  const AuroraSearchPage({super.key, required this.child, super.name});

  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => AuroraFlatRoute<T>(
    page: this,
    child: child,
    duration: AuroraMotion.search,
    reverseDuration: AuroraMotion.search,
    transition: (context, animation, secondary, child, reduce) {
      final t = animation.drive(CurveTween(curve: AuroraMotion.out));
      if (reduce) return auroraFade(animation, child);
      final rise = context.aurora.of(AuroraMotion.tabRise);
      return FadeTransition(
        opacity: t,
        child: AnimatedBuilder(
          animation: t,
          child: child,
          builder: (_, c) => Transform.translate(
            offset: Offset(0, rise * (1 - t.value)),
            child: c,
          ),
        ),
      );
    },
  );
}
