import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/widgets/aurora/aurora_shake.dart';
import '../../docs_copy.dart';
import '../../models/document_upload_state.dart';

/// The upload fields that can be invalid, in screen order.
enum UploadInvalid { file, name, category, expires }

/// Shake controllers, scroll keys and the "Save was tapped" flag for the
/// upload form (A6). Owned by the screen's `State`; call [dispose] there. It
/// notifies when the flag turns on, so the form can draw its help lines.
class UploadInvalidFields extends ChangeNotifier {
  final Map<UploadInvalid, AuroraShakeController> _shakes = {
    for (final f in UploadInvalid.values) f: AuroraShakeController(),
  };
  final Map<UploadInvalid, GlobalKey> _keys = {
    for (final f in UploadInvalid.values) f: GlobalKey(),
  };

  /// True once Save has been tapped with something missing.
  bool tried = false;

  /// The one-line help for [f] when it is missing, else null.
  static String? errorFor(DocumentUploadState s, UploadInvalid f) =>
      switch (f) {
        UploadInvalid.file => s.hasFile ? null : DocsCopy.uploadFileMissing,
        UploadInvalid.name =>
          s.name.trim().isEmpty ? DocsCopy.uploadNameMissing : null,
        UploadInvalid.category =>
          s.categoryId == null ? DocsCopy.uploadCategoryMissing : null,
        UploadInvalid.expires =>
          s.expires && s.expirationDate == null
              ? DocsCopy.uploadExpiryMissing
              : null,
      };

  /// The first missing field in screen order, or null when the form is ready.
  static UploadInvalid? firstInvalid(DocumentUploadState s) {
    for (final f in UploadInvalid.values) {
      if (errorFor(s, f) != null) return f;
    }
    return null;
  }

  /// Wraps [child] so [show] can shake it and scroll to it.
  Widget wrap(UploadInvalid f, Widget child) =>
      AuroraShake(key: _keys[f], controller: _shakes[f]!, child: child);

  /// Save was tapped with [first] missing: help lines on, [first] shakes and
  /// scrolls into view. Nothing is saved.
  void show(BuildContext context, UploadInvalid first) {
    tried = true;
    notifyListeners();
    _shakes[first]!.shake();
    final motion = AuroraMotion.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final field = _keys[first]!.currentContext;
      if (field == null || !field.mounted) return;
      Scrollable.ensureVisible(
        field,
        curve: AuroraMotion.out,
        duration: motion.jump(AuroraMotion.fade),
      );
    });
  }

  /// Forget the flag (a new file, a fresh form).
  void reset() {
    if (!tried) return;
    tried = false;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final c in _shakes.values) {
      c.dispose();
    }
    super.dispose();
  }
}
