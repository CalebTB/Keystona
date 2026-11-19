import 'package:url_launcher/url_launcher.dart';

import '../../subscription/repositories/subscription_repository.dart';

/// What "Restore purchases" did.
enum RestoreOutcome { restored, nothing, failed }

/// Restores purchases, then tells the server to re-read the subscription.
/// Never throws: a failure is [RestoreOutcome.failed].
Future<RestoreOutcome> restorePurchases(SubscriptionRepository store) async {
  try {
    final restored = await store.restore();
    await store.syncServer();
    return restored ? RestoreOutcome.restored : RestoreOutcome.nothing;
  } catch (_) {
    return RestoreOutcome.failed;
  }
}

/// Opens an external page. A null [uri] (page not published yet) does nothing.
Future<void> openExternal(Uri? uri) async {
  if (uri == null) return;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
}
