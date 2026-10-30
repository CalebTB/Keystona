import 'package:flutter/widgets.dart';

import '../shared/home_quick_actions.dart';
import 'setup_navigation.dart';

/// Scan, Emergency and Add task of the setup states, wired to their routes.
class SetupQuickActions extends StatelessWidget {
  const SetupQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return HomeQuickActions(
      onScan: () => SetupNavigation.openScan(context),
      onEmergency: () => SetupNavigation.openEmergency(context),
      onAddTask: () => SetupNavigation.openAddTask(context),
    );
  }
}
