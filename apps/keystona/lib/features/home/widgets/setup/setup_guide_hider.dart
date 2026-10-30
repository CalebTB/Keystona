import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/snackbar_service.dart';
import '../../providers/home_provider.dart';
import 'setup_copy.dart';

/// Builds a "hide the setup guide" callback: hides it optimistically through
/// the Home notifier and shows a snackbar when saving fails (the notifier
/// puts the guide back).
class SetupGuideHider extends ConsumerWidget {
  const SetupGuideHider({super.key, required this.builder});

  final Widget Function(BuildContext context, VoidCallback hide) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return builder(context, () => _hide(context, ref));
  }

  Future<void> _hide(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(homeProvider.notifier);
    try {
      await notifier.hideSetupGuide();
    } catch (_) {
      if (context.mounted) {
        SnackbarService.showError(context, SetupCopy.hideFailed);
      }
    }
  }
}
