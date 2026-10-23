import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/widgets/photo_picker.dart';

part 'shutoff_photo_source.g.dart';

/// Asks the user for a photo (camera or library) and returns its bytes, or
/// null when they cancel. Tests override [shutoffPhotoSourceProvider].
typedef ShutoffPhotoSource = Future<Uint8List?> Function(BuildContext context);

@riverpod
ShutoffPhotoSource shutoffPhotoSource(Ref ref) => (context) async {
      final file = await PhotoPicker.showPicker(context);
      return file?.readAsBytes();
    };
