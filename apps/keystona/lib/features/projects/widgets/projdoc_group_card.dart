import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_sizes.dart';

/// A rounded, bordered card whose rows are split by hairlines.
class ProjdocGroupCard extends StatelessWidget {
  const ProjdocGroupCard({
    super.key,
    required this.children,
    this.borderColor = AuroraColors.inkBorder,
  });

  final List<Widget> children;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(color: borderColor, width: AuroraBorders.regular),
      ),
      child: ClipRRect(
        borderRadius: AuroraRadius.xl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                const Divider(
                  height: AuroraBorders.hairline,
                  thickness: AuroraBorders.hairline,
                  color: AuroraColors.inkBorder,
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}
