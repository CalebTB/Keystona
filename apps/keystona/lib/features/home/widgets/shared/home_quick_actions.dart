import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../home_copy.dart';

/// Scan, Emergency and Add task. Offline, Scan and Add task are dimmed and
/// tapping them reports why through [onOfflineTap]; Emergency stays live.
class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({
    super.key,
    required this.onScan,
    required this.onEmergency,
    required this.onAddTask,
    this.offline = false,
    this.onOfflineTap,
  });

  final VoidCallback onScan;
  final VoidCallback onEmergency;
  final VoidCallback onAddTask;
  final bool offline;

  /// Called with the toast text when a dimmed action is tapped.
  final ValueChanged<String>? onOfflineTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: a.of(AuroraHomeTabSizes.quickPadH),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: _QuickAction(
              label: HomeCopy.quickScan,
              icon: Icons.document_scanner_outlined,
              dimmed: offline,
              onTap: offline
                  ? () => onOfflineTap?.call(HomeCopy.offlineScan)
                  : onScan,
            ),
          ),
          Flexible(
            child: _QuickAction(
              label: HomeCopy.quickEmergency,
              icon: Icons.warning_amber_rounded,
              accent: true,
              onTap: onEmergency,
            ),
          ),
          Flexible(
            child: _QuickAction(
              label: HomeCopy.quickAddTask,
              icon: Icons.add_rounded,
              dimmed: offline,
              onTap: offline
                  ? () => onOfflineTap?.call(HomeCopy.offlineAddTask)
                  : onAddTask,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.accent = false,
    this.dimmed = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool accent;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final circle = a.of(AuroraSizes.quickAction);
    return Opacity(
      opacity: dimmed ? AuroraOpacity.disabled : 1,
      child: AuroraPressable(
        onTap: onTap,
        semanticLabel: label,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: a.of(AuroraHomeTabSizes.quickItemWidth),
          ),
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: circle,
                  height: circle,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: accent
                          ? AuroraColors.coral
                          : AuroraColors.inkTileBorder,
                      width: accent
                          ? AuroraBorders.emphasis
                          : AuroraBorders.regular,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: a.of(AuroraHomeTabSizes.quickIcon),
                    color: AuroraColors.ink,
                  ),
                ),
                SizedBox(height: a.of(AuroraHomeTabSizes.quickGap)),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AuroraHomeTabType.quickLabel,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
