import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/dev/dev_switches.dart';
import '../../../core/motion/motion_prefs.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_toggle_row.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../settings/widgets/hub/settings_page.dart';
import '../../settings/widgets/hub/settings_page_header.dart';
import '../../settings/widgets/hub/settings_row.dart';
import '../../settings/widgets/hub/settings_top_bar.dart';
import '../../settings/widgets/hub/settings_section.dart';

/// Debug builds only (Settings, Developer). Dev switches and the motion
/// gallery. The route and the Settings row both sit behind `kDebugMode`.
class DevScreen extends ConsumerWidget {
  const DevScreen({super.key});

  Future<void> _replayFirstLaunch(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(MotionPrefs.firstLaunchArchSeenKey);
    if (!context.mounted) return;
    SnackbarService.showInfo(
      context,
      'First launch will play again on the next cold start.',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final switches = ref.watch(devSwitchesProvider);
    final notifier = ref.read(devSwitchesProvider.notifier);
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    final small = SizedBox(height: a.of(AuroraSpacing.space3));
    return SettingsPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsTopBar(onBack: context.pop),
          small,
          const SettingsPageHeader(eyebrow: 'DEBUG BUILD', title: 'Developer'),
          gap,
          SettingsSection(
            title: 'MOTION',
            rows: [
              SettingsRow(
                icon: CupertinoIcons.sparkles,
                title: 'Motion gallery',
                value: 'Tokens, replays, switches',
                onTap: () => context.push(AppRoutes.devMotion),
              ),
              SettingsRow(
                icon: CupertinoIcons.arrow_counterclockwise,
                title: 'Replay first launch',
                value: 'Clears first_launch_arch_seen',
                onTap: () => _replayFirstLaunch(context),
              ),
            ],
          ),
          gap,
          AuroraToggleRow(
            label: 'Force offline',
            helperText: 'isOnlineProvider reports offline',
            value: switches.forceOffline,
            onChanged: notifier.setForceOffline,
          ),
          small,
          AuroraToggleRow(
            label: 'Fail next save',
            helperText: 'One shot. Read by P2 (SaveButton)',
            value: switches.failNextSave,
            onChanged: (v) => notifier.arm(DevFailure.save, armed: v),
          ),
          small,
          AuroraToggleRow(
            label: 'Fail next upload',
            helperText: 'One shot. Read by P4 (uploads)',
            value: switches.failNextUpload,
            onChanged: (v) => notifier.arm(DevFailure.upload, armed: v),
          ),
        ],
      ),
    );
  }
}
