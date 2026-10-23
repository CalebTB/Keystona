import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../contacts_copy.dart';

/// "6 of 10 contacts on Free" with a small progress bar.
class ContactsUsageMeter extends StatelessWidget {
  const ContactsUsageMeter({
    super.key,
    required this.count,
    required this.limit,
  });

  final int count;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final fraction = limit == 0 ? 1.0 : (count / limit).clamp(0.0, 1.0);
    return Container(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space6,
        vertical: AuroraSpacing.space5,
      ),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ContactsCopy.meterTitle(count, limit),
                  style: AuroraContactType.meterTitle,
                ),
                SizedBox(height: a.of(AuroraSpacing.space1)),
                Text(ContactsCopy.meterCaption, style: AuroraType.meta),
              ],
            ),
          ),
          SizedBox(width: a.of(AuroraSpacing.space5)),
          ExcludeSemantics(
            child: Container(
              width: a.of(AuroraContactSizes.meterWidth),
              height: a.of(AuroraContactSizes.meterHeight),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: AuroraRadius.bar,
                border: Border.all(
                  color: AuroraColors.inkBorderStrong,
                  width: AuroraBorders.regular,
                ),
              ),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: fraction,
                heightFactor: 1,
                child: const ColoredBox(color: AuroraColors.cobalt),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
