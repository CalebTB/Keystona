import 'package:flutter/material.dart';

import '../../theme/aurora_colors.dart';
import '../../theme/aurora_radius.dart';
import '../../theme/aurora_scale.dart';
import '../../theme/aurora_shadows.dart';
import '../../theme/aurora_sizes.dart';
import '../../theme/aurora_spacing.dart';
import 'aurora_pressable.dart';

/// Standard content container.
///
/// Paper, 1 pt ink 12% border, 16 radius, 14 padding. No shadow by default.
/// [accentColor] adds the 4 pt colored left rule used on urgent cards and rows
/// (coral overdue, amber soon).
class AuroraCard extends StatelessWidget {
  const AuroraCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.onLongPress,
    this.shadow = false,
    this.accentColor,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  /// Long-press opens the row's context menu (kit: replaces ⋯ buttons).
  final VoidCallback? onLongPress;

  /// Set [shadow] to add the subtle card lift (opt-in, not default).
  final bool shadow;

  /// Colored left rule. Null for none.
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    Widget body = Padding(
      padding: padding ?? a.all(AuroraSpacing.space6),
      child: child,
    );
    if (accentColor != null) {
      body = ClipRRect(
        borderRadius: AuroraRadius.xl,
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(left: AuroraBorders.accentRule),
              child: body,
            ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: AuroraBorders.accentRule,
              child: ColoredBox(color: accentColor!),
            ),
          ],
        ),
      );
    }
    final inner = DecoratedBox(
      decoration: BoxDecoration(
        color: AuroraColors.paper,
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
        boxShadow: shadow ? AuroraShadows.card : null,
      ),
      child: body,
    );

    if (onTap == null && onLongPress == null) return inner;
    return AuroraPressable(
      onTap: onTap,
      onLongPress: onLongPress,
      child: inner,
    );
  }
}
