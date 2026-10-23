import 'shutoff_local.dart';
import 'shutoff_photo.dart';
import 'utility_shutoff.dart';

/// Everything one shutoff screen renders: the main shutoff, its local
/// shutoffs, its photos and a signed URL per photo (keyed by photo id).
class ShutoffDetail {
  const ShutoffDetail({
    required this.shutoff,
    this.locals = const [],
    this.photos = const [],
    this.photoUrls = const {},
  });

  final UtilityShutoff shutoff;
  final List<ShutoffLocal> locals;
  final List<ShutoffPhoto> photos;

  /// photo id -> signed URL (valid about one hour). Missing = not signed.
  final Map<String, String> photoUrls;

  List<ShutoffPhoto> get mainPhotos =>
      photos.where((p) => p.localId == null).toList();

  List<ShutoffPhoto> photosForLocal(String localId) =>
      photos.where((p) => p.localId == localId).toList();
}
