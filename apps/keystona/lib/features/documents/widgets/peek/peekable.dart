import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/motion/haptics.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../models/document.dart';
import '../detail/document_file_viewer.dart';
import 'peek_overlay.dart';

/// D3: long-press a document row to peek at it.
///
/// Hold: a preview grows out of the row over a blurred list. Let go: it
/// shrinks back. Keep holding for [AuroraMotionDocs.peekHold] (the honest
/// stand-in for "press harder", since new iPhones have no force touch): it
/// grows to the full viewer.
///
/// Privacy (S5): the overlay goes the moment the app leaves the foreground,
/// and decoded pages live in memory only.
class Peekable extends ConsumerStatefulWidget {
  const Peekable({
    super.key,
    required this.documentId,
    required this.title,
    required this.child,
  });

  final String documentId;
  final String title;
  final Widget child;

  @override
  ConsumerState<Peekable> createState() => _PeekableState();
}

class _PeekableState extends ConsumerState<Peekable>
    with WidgetsBindingObserver {
  /// Every mounted row by document id, oldest first. A list that rebuilds
  /// while the viewer is open (search results re-run, a category list
  /// re-sorts) swaps this row for a new element of the same document; Back
  /// must shrink into whichever row is on screen when it starts.
  static final Map<String, List<_PeekableState>> _live =
      <String, List<_PeekableState>>{};

  OverlayEntry? _entry;
  PeekOverlayController? _controller;
  Timer? _hold;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    (_live[widget.documentId] ??= <_PeekableState>[]).add(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final rows = _live[widget.documentId];
    rows?.remove(this);
    if (rows != null && rows.isEmpty) _live.remove(widget.documentId);
    _hold?.cancel();
    _remove();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _hold?.cancel();
      _controller?.cut();
    }
  }

  void _remove() {
    _entry?.remove();
    _entry = null;
    _controller = null;
  }

  void _start() {
    if (_entry != null) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    final controller = PeekOverlayController();
    _controller = controller;
    final entry = OverlayEntry(
      builder: (_) => PeekOverlay(
        controller: controller,
        documentId: widget.documentId,
        title: widget.title,
        rowRect: rect,
        onClosed: _remove,
        onPopped: _popped,
      ),
    );
    _entry = entry;
    Overlay.of(context, rootOverlay: true).insert(entry);
    AuroraHaptics.medium(context);
    _hold = Timer(AuroraMotionDocs.peekGrow + AuroraMotionDocs.peekHold, () {
      if (!mounted) return;
      AuroraHaptics.firm(context);
      controller.pop();
    });
  }

  void _release() {
    _hold?.cancel();
    _controller?.dismiss();
  }

  /// This row's rectangle, or null when it is gone or off screen.
  Rect? _ownRect() {
    if (!mounted) return null;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    return rect.overlaps(screen) ? rect : null;
  }

  /// The rectangle of the row for this document now: this one, else the row
  /// that replaced it, else null (Back then fades, the default).
  Rect? _measure() {
    final own = _ownRect();
    if (own != null) return own;
    final rows = _live[widget.documentId];
    if (rows == null) return null;
    for (final row in rows.reversed) {
      final rect = row._ownRect();
      if (rect != null) return rect;
    }
    return null;
  }

  void _popped(Document? document) {
    if (!mounted || document == null) {
      _remove();
      return;
    }
    DocumentFileViewer.open(
      context,
      document,
      instant: true,
      rowRect: _measure,
    );
    // The viewer paints its first frame under the overlay before it goes.
    WidgetsBinding.instance.addPostFrameCallback((_) => _remove());
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: _start,
      onLongPressUp: _release,
      onLongPressCancel: _release,
      child: widget.child,
    );
  }
}
