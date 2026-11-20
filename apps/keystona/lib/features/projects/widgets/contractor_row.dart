import 'package:flutter/cupertino.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_chip.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../contractors_copy.dart';
import 'contractor_avatar.dart';
import 'projdoc_bar.dart';

/// The status word next to a contractor's name.
enum ContractorStatus { none, onSite, done }

/// One contractor on the list: avatar, name and status, phase and person,
/// what has been paid with a bar, and a chevron.
class ContractorRow extends StatelessWidget {
  const ContractorRow({
    super.key,
    required this.initials,
    required this.pinned,
    required this.title,
    required this.meta,
    required this.status,
    required this.moneyText,
    required this.fraction,
    required this.paidInFull,
    required this.onTap,
  });

  final String initials;
  final bool pinned;
  final String title;

  /// `TILE & FIXTURES · MIKE ALVAREZ`; empty hides the line.
  final String meta;
  final ContractorStatus status;

  /// `$1,400 of $2,800 paid`; null hides the money line and bar.
  final String? moneyText;
  final double fraction;
  final bool paidInFull;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final tone = paidInFull ? AuroraColors.limeDeep : AuroraColors.ink;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: title,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraPeopleSizes.contractorRowMin),
        ),
        child: Padding(
          padding: a.all(AuroraSpacing.space7),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ContractorAvatar(initials: initials, pinned: pinned),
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
                        Text(title, style: AuroraPeopleType.rowName),
                        if (status == ContractorStatus.onSite)
                          StatusChip.scheduled(
                            label: ContractorsCopy.onSiteToday,
                          ),
                        if (status == ContractorStatus.done)
                          const StatusChip(
                            label: ContractorsCopy.done,
                            background: AuroraColors.paper,
                            foreground: AuroraColors.limeDeep,
                            borderColor: AuroraColors.limeDeep,
                          ),
                      ],
                    ),
                    if (meta.isNotEmpty) ...[
                      SizedBox(height: a.of(AuroraSpacing.space1)),
                      Text(meta.toUpperCase(), style: AuroraType.meta),
                    ],
                    if (moneyText != null) ...[
                      SizedBox(height: a.of(AuroraSpacing.space3)),
                      Row(
                        children: [
                          Flexible(
                            flex: AuroraPeopleSizes.secondaryFlex,
                            child: ProjdocBar(
                              fraction: fraction,
                              color: paidInFull
                                  ? AuroraColors.limeDeep
                                  : AuroraColors.cobalt,
                            ),
                          ),
                          SizedBox(width: a.of(AuroraSpacing.space4)),
                          Flexible(
                            flex: AuroraPeopleSizes.primaryFlex,
                            child: Text(
                              moneyText!,
                              style: AuroraPeopleType.moneyLine
                                  .copyWith(color: tone),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space3)),
              Padding(
                padding: EdgeInsets.only(top: a.of(AuroraSpacing.space3)),
                child: Icon(
                  CupertinoIcons.chevron_forward,
                  size: a.of(AuroraPeopleSizes.chevron),
                  color: AuroraColors.inkPlaceholder,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
