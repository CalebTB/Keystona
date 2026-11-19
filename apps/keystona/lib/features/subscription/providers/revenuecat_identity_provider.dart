import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config.dart';
import '../services/revenuecat_identity.dart';

part 'revenuecat_identity_provider.g.dart';

/// One identity object; the session hooks keep it alive. Tests override it with a fake gateway.
@riverpod
RevenueCatIdentity revenueCatIdentity(Ref ref) => RevenueCatIdentity(
  const SdkPurchasesGateway(),
  configured: () => AppConfig.revenuecatConfigured,
);
