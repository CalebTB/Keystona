import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../home_profile/widgets/shared/item_row_group.dart';
import '../../../home_profile/widgets/shared/mono_section_label.dart';
import '../../hub_copy.dart';
import '../../models/emergency_hub_overview.dart';
import '../../presenters/shutoff_summary.dart';
import 'hub_shutoff_row.dart';

/// "SHUTOFFS · 2 OF 3 READY" and the three shutoff rows (water, electrical
/// panel, gas: set-up ones sink to the bottom).
class HubShutoffsSection extends StatelessWidget {
  const HubShutoffsSection({
    super.key,
    required this.overview,
    required this.ready,
    required this.onOpen,
  });

  final EmergencyHubOverview overview;
  final int ready;

  /// Opens the shutoff of this type: its page when ready, else its Setup.
  final void Function(String utilityType, {required bool isReady}) onOpen;

  static const _types = ['water', 'electrical', 'gas'];

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final rows = [
      for (final type in _types) (type, overview.shutoffFor(type)),
    ]..sort((x, y) {
        final xr = x.$2?.isComplete ?? false;
        final yr = y.$2?.isComplete ?? false;
        return xr == yr ? 0 : (xr ? -1 : 1);
      });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MonoSectionLabel(
          HubCopy.shutoffsLabel(ready, _types.length),
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        ItemRowGroup(
          children: [
            for (final (type, shutoff) in rows)
              HubShutoffRow(
                utilityType: type,
                ready: shutoff?.isComplete ?? false,
                location: shutoff?.locationDescription,
                summary: shutoff == null
                    ? null
                    : ShutoffSummary.line(
                        shutoff,
                        localCount: overview.localCountFor(type),
                      ),
                onTap: () =>
                    onOpen(type, isReady: shutoff?.isComplete ?? false),
              ),
          ],
        ),
      ],
    );
  }
}
