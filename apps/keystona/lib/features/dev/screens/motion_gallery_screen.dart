import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/motion/motion_debug.dart';
import '../../../core/motion/motion_flags.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_toggle_row.dart';
import '../../settings/widgets/hub/settings_page.dart';
import '../../settings/widgets/hub/settings_page_header.dart';
import '../../settings/widgets/hub/settings_top_bar.dart';
import '../widgets/motion_demos.dart';
import '../widgets/motion_token_list.dart';

/// Debug builds only. The motion tokens, the rebuilt animations (tap to
/// replay), and switches for Reduce Motion, Low Power Mode and each flag
/// group. Integration test `integration_test/motion/motion_gallery_test.dart`
/// drives this screen. P2 adds the arch painters here.
class MotionGalleryScreen extends ConsumerWidget {
  const MotionGalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final debug = ref.watch(motionDebugProvider);
    final notifier = ref.read(motionDebugProvider.notifier);
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    final small = SizedBox(height: a.of(AuroraSpacing.space3));
    return SettingsPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsTopBar(onBack: context.pop),
          small,
          const SettingsPageHeader(eyebrow: 'DEBUG BUILD', title: 'Motion'),
          gap,
          Text('SWITCHES', style: AuroraType.label),
          small,
          AuroraToggleRow(
            label: 'Reduce Motion',
            helperText: 'Forces the 150 ms crossfade path',
            value: debug.reduceMotion,
            onChanged: notifier.setReduceMotion,
          ),
          small,
          AuroraToggleRow(
            label: 'Low Power Mode',
            helperText: 'Pauses loops',
            value: debug.lowPower,
            onChanged: notifier.setLowPower,
          ),
          for (final group in MotionGroup.values) ...[
            small,
            AuroraToggleRow(
              label: 'Flag: ${group.name}',
              helperText: debug.disabledGroups.contains(group)
                  ? 'Off, on the Reduce Motion path'
                  : 'On',
              value: !debug.disabledGroups.contains(group),
              onChanged: (v) => notifier.setGroup(group, enabled: v),
            ),
          ],
          gap,
          Text('REBUILT ANIMATIONS', style: AuroraType.label),
          small,
          const MotionDemos(),
          gap,
          Text('TOKENS', style: AuroraType.label),
          small,
          const MotionTokenList(),
        ],
      ),
    );
  }
}
