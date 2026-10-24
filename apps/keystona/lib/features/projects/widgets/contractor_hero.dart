import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_chip.dart';
import '../contractors_copy.dart';
import 'contractor_avatar.dart';

/// Avatar at the left; at the right the trade and a status chip, the name
/// and the person to ask for.
class ContractorHero extends StatelessWidget {
  const ContractorHero({
    super.key,
    required this.initials,
    required this.pinned,
    required this.title,
    this.trade,
    this.person,
    this.onSite = false,
    this.done = false,
  });

  final String initials;
  final bool pinned;
  final String title;

  /// `TILE & BATH`; null hides it.
  final String? trade;
  final String? person;
  final bool onSite;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ContractorAvatar(initials: initials, pinned: pinned, hero: true),
        SizedBox(width: a.of(AuroraSpacing.space6)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: a.of(AuroraSpacing.space3),
                runSpacing: a.of(AuroraSpacing.space1),
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (trade != null)
                    Text(trade!.toUpperCase(), style: AuroraType.label),
                  if (onSite)
                    StatusChip.scheduled(label: ContractorsCopy.onSiteToday),
                  if (done)
                    const StatusChip(
                      label: ContractorsCopy.done,
                      background: AuroraColors.paper,
                      foreground: AuroraColors.limeDeep,
                      borderColor: AuroraColors.limeDeep,
                    ),
                ],
              ),
              SizedBox(height: a.of(AuroraSpacing.space1)),
              Semantics(
                header: true,
                child: Text(title, style: AuroraPeopleType.heroTitle),
              ),
              if (person != null) ...[
                SizedBox(height: a.of(AuroraSpacing.space1)),
                Text(
                  person!,
                  style: AuroraType.body.copyWith(
                    color: AuroraColors.inkSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
