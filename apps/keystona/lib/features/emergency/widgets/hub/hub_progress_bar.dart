import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../hub_copy.dart';

/// Five outlined segments and "0 OF 5 READY". Done segments are olive; the
/// next one is outlined in cobalt.
class HubProgressBar extends StatelessWidget {
  const HubProgressBar({super.key, required this.ready, required this.total});

  final int ready;
  final int total;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              for (var i = 0; i < total; i++) ...[
                if (i > 0) SizedBox(width: a.of(AuroraSpacing.space1)),
                Expanded(
                  child: _Segment(done: i < ready, current: i == ready),
                ),
              ],
            ],
          ),
        ),
        SizedBox(width: a.of(AuroraSpacing.space5)),
        Text(HubCopy.progressLabel(ready, total), style: AuroraType.label),
      ],
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.done, required this.current});

  final bool done;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final color = done
        ? AuroraColors.olive
        : current
        ? AuroraColors.cobalt
        : AuroraColors.inkInputBorder;
    return Container(
      height: a.of(AuroraEmergencySizes.progressSegment),
      decoration: BoxDecoration(
        color: done ? AuroraColors.olive : AuroraColors.paper,
        borderRadius: AuroraRadius.full,
        border: Border.all(color: color, width: AuroraBorders.emphasis),
      ),
    );
  }
}
