import 'package:flutter/material.dart';

import '../../../../core/widgets/offline_banner.dart';
import '../../../../core/widgets/offline_copy.dart';
import '../../services/home_format.dart';

/// "You're offline" with the last synced time (kit 2.29): the shared
/// [OfflineBanner] with Home's second line. Home's own sync chip carries the
/// sync progress, so the banner shows no sync phases here.
class HomeOfflineBanner extends StatelessWidget {
  const HomeOfflineBanner({super.key, required this.lastSynced});

  final DateTime? lastSynced;

  @override
  Widget build(BuildContext context) {
    final synced = lastSynced;
    return OfflineBanner(
      detail: OfflineCopy.home(
        synced == null ? null : HomeFormat.clock(synced),
      ),
    );
  }
}
