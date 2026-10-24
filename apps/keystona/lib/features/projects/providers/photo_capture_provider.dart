import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../services/photo_capture_service.dart';

part 'photo_capture_provider.g.dart';

/// Camera / library access behind an interface so tests can fake it.
@riverpod
PhotoCaptureService photoCaptureService(Ref ref) =>
    const DevicePhotoCaptureService();
