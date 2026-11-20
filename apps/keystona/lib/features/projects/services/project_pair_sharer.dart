import 'dart:ui' show Rect;

import '../../report/services/project_share_launcher.dart';
import '../../report/services/project_share_service.dart';
import '../project_share_copy.dart';

/// Makes the before / after picture and opens the share sheet with it. Used
/// by the ProjectShare sheet and the compare screen.
class ProjectPairSharer {
  const ProjectPairSharer({required this.service, required this.launcher});

  final ProjectShareService service;
  final ProjectShareLauncher launcher;

  /// False when a photo could not be loaded (nothing was shared). Other
  /// failures throw; the caller shows one message for both.
  Future<bool> share({
    required String projectId,
    required String beforePath,
    required String afterPath,
    Rect? origin,
  }) async {
    final pair = await service.composePair(
      projectId: projectId,
      beforePath: beforePath,
      afterPath: afterPath,
      beforeLabel: ProjectShareCopy.beforeBadge,
      afterLabel: ProjectShareCopy.afterBadge,
    );
    if (pair == null) return false;
    await launcher.shareImage(
      pair.png,
      'before-and-after-$projectId.png',
      origin: origin,
    );
    return true;
  }
}
