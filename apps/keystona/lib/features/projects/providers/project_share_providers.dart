import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../report/providers/report_providers.dart';
import '../../report/services/project_photo_loader.dart';
import '../../report/services/project_share_launcher.dart';
import '../../report/services/project_share_service.dart';
import '../services/project_pair_sharer.dart';
import 'project_photos_repository_provider.dart';

part 'project_share_providers.g.dart';

/// The system share sheet. Tests override it with a recorder.
@riverpod
ProjectShareLauncher projectShareLauncher(Ref ref) =>
    const SharePlusProjectShareLauncher();

/// Publishes a project link and builds the pair picture. Tests override it.
@riverpod
ProjectShareService projectShareService(Ref ref) {
  final photos = ref.watch(projectPhotosRepositoryProvider);
  return ProjectShareService(
    repository: ref.watch(reportRepositoryProvider),
    photos: ProjectPhotoLoader(sign: photos.signUrls),
  );
}

/// The before / after picture flow (compose, then the share sheet).
@riverpod
ProjectPairSharer projectPairSharer(Ref ref) => ProjectPairSharer(
  service: ref.watch(projectShareServiceProvider),
  launcher: ref.watch(projectShareLauncherProvider),
);
