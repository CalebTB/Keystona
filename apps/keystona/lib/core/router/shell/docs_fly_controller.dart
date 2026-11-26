import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Remembers which file came out of the camera, so a save knows to fly (C4).
///
/// Marked when the camera hands the scan back; checked (and cleared) when the
/// save of that very file succeeds. A different file never matches, so a mark
/// left by an abandoned flow cannot trigger a later, unrelated save.
abstract final class ScannedFile {
  static String? _path;

  static void mark(File file) => _path = file.path;

  /// True once for the file that was marked.
  static bool consume(File file) {
    final match = _path != null && _path == file.path;
    if (match) _path = null;
    return match;
  }

  @visibleForTesting
  static void reset() => _path = null;
}

/// C4 in the app shell: a scanned document was saved, so its page flies into
/// the Docs tab, the tab bumps and a badge counts the new documents.
///
/// The save calls [scanSaved] only after it succeeded (S1). The shell's
/// `DocsFlyHost` plays the flight (or skips it under Reduce Motion) and then
/// calls [land]; the badge clears when the Docs tab is shown ([clearBadge]).
class ShellDocsFly extends ChangeNotifier {
  int _badge = 0;
  int _bumpToken = 0;
  int _flyToken = 0;
  File? _snapshot;

  /// New documents since the Docs tab was last shown.
  int get badge => _badge;

  /// Changes each time the tab should bump.
  int get bumpToken => _bumpToken;

  /// Changes for each saved scan, so the host starts its flight.
  int get flyToken => _flyToken;

  /// The page to fly: the first page of the scan, decoded small by the host.
  File? get snapshot => _snapshot;

  /// A scanned document was saved.
  void scanSaved(File? snapshot) {
    _snapshot = snapshot;
    _flyToken++;
    notifyListeners();
  }

  /// The page arrived (or there was no flight): count it and bump the tab.
  void land() {
    _badge++;
    _bumpToken++;
    notifyListeners();
  }

  void clearBadge() {
    if (_badge == 0) return;
    _badge = 0;
    notifyListeners();
  }
}

/// The shell's one [ShellDocsFly]. Not auto-disposed on purpose: it lives with
/// the signed-in app, and holds nothing but a count.
final shellDocsFlyProvider = Provider<ShellDocsFly>((ref) {
  final fly = ShellDocsFly();
  ref.onDispose(fly.dispose);
  return fly;
});
