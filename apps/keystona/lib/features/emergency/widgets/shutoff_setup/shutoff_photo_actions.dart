import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/aurora/aurora_sheet.dart';
import '../../presenters/shutoff_photo_draft.dart';
import '../../providers/shutoff_photo_source.dart';
import '../../shutoff_copy.dart';

/// What happens when a photo slot is tapped: an empty slot asks for a photo
/// (camera or library); a full one offers Replace and Remove.
abstract final class ShutoffPhotoActions {
  /// The slot's next state, or null when the user cancelled.
  static Future<ShutoffPhotoDraft?> change(
    BuildContext context,
    WidgetRef ref,
    ShutoffPhotoDraft draft,
  ) async {
    final source = ref.read(shutoffPhotoSourceProvider);
    if (draft.hasImage) {
      final choice = await AuroraSheet.actionSheet(
        context,
        title: ShutoffCopy.photoTitle,
        actions: const [
          AuroraSheetAction(label: ShutoffCopy.photoReplace),
          AuroraSheetAction(label: ShutoffCopy.photoRemove, destructive: true),
        ],
      );
      if (choice == null) return null;
      if (choice == 1) return draft.withRemoved();
    }
    if (!context.mounted) return null;
    final bytes = await source(context);
    return bytes == null ? null : draft.withPicked(bytes);
  }
}
