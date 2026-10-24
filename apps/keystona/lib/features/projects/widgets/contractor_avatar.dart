import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';

/// Round initials avatar. Coral fill with paper text when the contact is
/// pinned in Emergency, an ink outline otherwise (as on the contact rows).
class ContractorAvatar extends StatelessWidget {
  const ContractorAvatar({
    super.key,
    required this.initials,
    required this.pinned,
    this.hero = false,
  });

  final String initials;
  final bool pinned;

  /// The larger avatar on the detail screen.
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final side = context.aurora.of(
      hero ? AuroraPeopleSizes.heroAvatar : AuroraPeopleSizes.rowAvatar,
    );
    final base =
        hero ? AuroraPeopleType.heroInitials : AuroraPeopleType.initials;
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
                width: AuroraBorders.emphasis,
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
