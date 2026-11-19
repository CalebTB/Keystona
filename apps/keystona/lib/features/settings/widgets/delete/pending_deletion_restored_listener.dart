import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/snackbar_service.dart';
import '../../providers/pending_deletion_guard.dart';
import '../../settings_copy.dart';

/// Shows the one "account restored" snackbar after the guard cancels a pending
/// deletion on sign-in, then acknowledges it. Mount once, below `MaterialApp`
/// (its `builder`), so it outlives every screen.
class PendingDeletionRestoredListener extends ConsumerWidget {
  const PendingDeletionRestoredListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<PendingDeletionNotice>(pendingDeletionGuardProvider, (_, next) {
      if (next != PendingDeletionNotice.restored) return;
      SnackbarService.showSuccess(
        context,
        SettingsDataCopy.deletionRestored,
        subtitle: SettingsDataCopy.deletionRestoredSub,
      );
      ref.read(pendingDeletionGuardProvider.notifier).acknowledge();
    });
    return child;
  }
}
