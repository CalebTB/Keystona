import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../../../core/widgets/photo_picker.dart';

/// A photo taken or chosen on the device, ready to upload.
class CapturedPhoto {
  const CapturedPhoto({
    required this.bytes,
    required this.fileName,
    required this.takenAt,
    this.thumbnail,
  });

  final Uint8List bytes;
  final Uint8List? thumbnail;
  final String fileName;
  final DateTime takenAt;
}

/// Camera and library access for project photos. Tests override
/// `photoCaptureServiceProvider` with a fake.
abstract interface class PhotoCaptureService {
  /// Opens the camera. Null when the user cancels.
  Future<CapturedPhoto?> fromCamera();

  /// Opens the library. Null when the user cancels.
  Future<CapturedPhoto?> fromLibrary();
}

/// [PhotoCaptureService] over the shared [PhotoPicker].
class DevicePhotoCaptureService implements PhotoCaptureService {
  const DevicePhotoCaptureService();

  /// Longest side and JPEG quality of grid thumbnails.
  static const thumbSide = 400;
  static const thumbQuality = 70;

  @override
  Future<CapturedPhoto?> fromCamera() async =>
      _read(await PhotoPicker.pickFromCamera(), DateTime.now());

  @override
  Future<CapturedPhoto?> fromLibrary() async {
    final file = await PhotoPicker.pickFromGallery();
    return _read(file, file == null ? null : await file.lastModified());
  }

  Future<CapturedPhoto?> _read(File? file, DateTime? takenAt) async {
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    Uint8List? thumb;
    try {
      thumb = await FlutterImageCompress.compressWithFile(
        file.absolute.path,
        minWidth: thumbSide,
        minHeight: thumbSide,
        quality: thumbQuality,
      );
    } catch (_) {
      thumb = null; // the grid then falls back to the original
    }
    return CapturedPhoto(
      bytes: bytes,
      thumbnail: thumb,
      fileName: file.uri.pathSegments.last,
      takenAt: takenAt ?? DateTime.now(),
    );
  }
}
