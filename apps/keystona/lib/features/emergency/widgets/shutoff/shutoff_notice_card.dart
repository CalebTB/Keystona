import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';

/// An outlined note with an icon at the start: the amber "Don't turn it back
/// on yourself", the coral "Standing water near the panel?", the coral gas
/// note in the Setup sheet and the hairline context note in the Local sheet.
/// No tinted fill.
class ShutoffNoticeCard extends StatelessWidget {
  const ShutoffNoticeCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.borderColor,
    required this.child,
    this.borderWidth = AuroraBorders.emphasis,
    this.radius = AuroraRadius.xl,
    this.centered = false,
  });

  final IconData icon;
  final Color iconColor;
  final Color borderColor;
  final double borderWidth;
  final BorderRadius radius;
  final Widget child;

  /// Centers the icon against the text (single-line notes).
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: Padding(
        padding: a.symmetric(
          horizontal: AuroraSpacing.space6,
          vertical: AuroraSpacing.space5,
        ),
        child: Row(
          crossAxisAlignment: centered
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(
                icon,
                size: a.of(AuroraIconSizes.md),
                color: iconColor,
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
