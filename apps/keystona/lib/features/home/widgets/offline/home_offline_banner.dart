import 'package:flutter/material.dart';

import '../../../../core/widgets/offline_banner.dart';
import '../../services/home_format.dart';

/// "You're offline" with the last synced time (kit 2.29). The core banner
/// hides itself once connectivity is back.
class HomeOfflineBanner extends StatelessWidget {
  const HomeOfflineBanner({super.key, required this.lastSynced});

  final DateTime? lastSynced;

  @override
  Widget build(BuildContext context) {
    final synced = lastSynced;
    return OfflineBanner(
      lastSynced: synced == null ? null : HomeFormat.clock(synced),
    );
  }
}
