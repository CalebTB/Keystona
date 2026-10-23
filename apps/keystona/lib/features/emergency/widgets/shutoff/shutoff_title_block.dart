import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_home_shared.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../shutoff_copy.dart';
import '../hub/hub_status_pill.dart';

/// The eyebrow ("WATER SHUTOFF" plus the READY pill) and the heading
/// ("Turn off the water") of a shutoff page.
class ShutoffTitleBlock extends StatelessWidget {
  const ShutoffTitleBlock({
    super.key,
    required this.utilityType,
    required this.ready,
  });

  final String utilityType;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: a.of(AuroraSpacing.space2),
          children: [
            Text(
              ShutoffCopy.eyebrow(utilityType),
              style: AuroraType.label.copyWith(fontWeight: FontWeight.w600),
            ),
            if (ready) const HubStatusPill(ready: true),
          ],
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Semantics(
          header: true,
          child: Text(
            ShutoffCopy.heading(utilityType),
            style: AuroraHomeType.itemTitle,
          ),
        ),
      ],
    );
  }
}
