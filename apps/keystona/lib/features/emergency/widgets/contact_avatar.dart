import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';

/// Round initials avatar. Coral fill with paper text when pinned, an ink
/// outline otherwise.
class ContactAvatar extends StatelessWidget {
  const ContactAvatar({
    super.key,
    required this.initials,
    required this.pinned,
    this.hero = false,
  });

  final String initials;
  final bool pinned;

  /// The large avatar on the detail screen.
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final side = a.of(
      hero ? AuroraContactSizes.heroAvatar : AuroraContactSizes.avatar,
    );
    final base = hero
        ? AuroraContactType.heroInitials
        : AuroraContactType.initials;
    return Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: pinned ? AuroraColors.coral : AuroraColors.paper,
        border: pinned
            ? null
            : Border.all(
                color: AuroraColors.inkTileBorder,
                width: AuroraBorders.regular,
              ),
      ),
      child: ExcludeSemantics(
        child: Text(
          initials,
          maxLines: 1,
          style: base.copyWith(
            color: pinned ? AuroraColors.paper : AuroraColors.ink,
          ),
        ),
      ),
    );
  }
}
