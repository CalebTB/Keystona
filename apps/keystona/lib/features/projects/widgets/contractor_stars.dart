import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../contractors_copy.dart';

/// Five tappable stars. A filled star is lime inside an olive outline; an
/// empty one is an ink outline. The note under the stars carries the words.
class ContractorStars extends StatelessWidget {
  const ContractorStars({super.key, required this.rating, required this.onRate});

  /// 1-5, or null for none.
  final int? rating;
  final ValueChanged<int> onRate;

  @override
  Widget build(BuildContext context) {
    final size = context.aurora.of(AuroraPeopleSizes.star);
    final current = rating ?? 0;
    return Wrap(
      children: [
        for (var n = 1; n <= AuroraPeopleSizes.stars; n++)
          AuroraPressable(
            onTap: () => onRate(n),
            semanticLabel: ContractorsCopy.starLabel(n),
            selected: n == current,
            enforceTouchTarget: true,
            child: _Star(size: size, filled: n <= current),
          ),
      ],
    );
  }
}

class _Star extends StatelessWidget {
  const _Star({required this.size, required this.filled});

  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    if (!filled) {
      return Icon(
        Icons.star_outline_rounded,
        size: size,
        color: AuroraColors.inkCheckBorder,
      );
    }
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.star_rounded, size: size, color: AuroraColors.limeDeep),
        Icon(
          Icons.star_rounded,
          size: size * AuroraPeopleSizes.starInner,
          color: AuroraColors.lime,
        ),
      ],
    );
  }
}
