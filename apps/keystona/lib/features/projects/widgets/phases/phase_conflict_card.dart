import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_phases.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../phases_copy.dart';

/// Amber-outlined question shown when a second phase is set Active: "{name} is
/// still active. Mark it done?" with "Mark it done" / "Keep both active".
class PhaseConflictCard extends StatelessWidget {
  const PhaseConflictCard({
    super.key,
    required this.otherName,
    required this.onMarkDone,
    required this.onKeepBoth,
  });

  final String otherName;
  final VoidCallback onMarkDone;
  final VoidCallback onKeepBoth;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: a.all(AuroraSpacing.space5),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.md,
          border: Border.all(
            color: AuroraColors.amber,
            width: AuroraBorders.emphasis,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: otherName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(text: PhasesCopy.conflictSuffix),
                ],
              ),
              style: AuroraType.body,
            ),
            SizedBox(height: a.of(AuroraSpacing.space4)),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _Choice(
                      label: PhasesCopy.markItDone,
                      filled: true,
                      onTap: onMarkDone,
                    ),
                  ),
                  SizedBox(width: a.of(AuroraSpacing.space3)),
                  Expanded(
                    child: _Choice(
                      label: PhasesCopy.keepBoth,
                      filled: false,
                      onTap: onKeepBoth,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraPhaseSizes.actionHeight),
        ),
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(
          horizontal: a.of(AuroraSpacing.space3),
          vertical: a.of(AuroraSpacing.space2),
        ),
        decoration: BoxDecoration(
          color: filled ? AuroraColors.cobalt : null,
          borderRadius: AuroraRadius.full,
          border: filled
              ? null
              : Border.all(
                  color: AuroraColors.inkBorderStrong,
                  width: AuroraBorders.emphasis,
                ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AuroraType.buttonSm.copyWith(
            color: filled ? AuroraColors.paper : AuroraColors.ink,
          ),
        ),
      ),
    );
  }
}
