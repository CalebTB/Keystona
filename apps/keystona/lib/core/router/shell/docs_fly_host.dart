import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/aurora_colors.dart';
import '../../theme/aurora_motion.dart';
import '../../theme/aurora_radius.dart';
import '../../theme/aurora_scale.dart';
import 'docs_fly_controller.dart';

/// Plays C4's flight for the app shell. Wrap the shell with it: it listens to
/// [ShellDocsFly], and when a scanned document was saved it flies a small
/// snapshot of the page from the middle of the screen to the Docs tab icon
/// ([iconKey]) on the root overlay (above any pushed screen), then lands it:
/// the tab bumps and the badge appears.
///
/// Reduce Motion, or no snapshot, or no overlay: no flight, the badge only.
/// The badge clears whenever the Docs tab is shown ([currentIndex] becomes
/// [docsTab]) or tapped again.
class DocsFlyHost extends ConsumerStatefulWidget {
  const DocsFlyHost({
    super.key,
    required this.currentIndex,
    required this.iconKey,
    required this.child,
  });

  static const int docsTab = 1;

  final int currentIndex;

  /// Key of the Docs tab icon, the flight's target.
  final GlobalKey iconKey;
  final Widget child;

  @override
  ConsumerState<DocsFlyHost> createState() => _DocsFlyHostState();
}

class _DocsFlyHostState extends ConsumerState<DocsFlyHost> {
  late final ShellDocsFly _fly;
  int _seenToken = 0;
  OverlayEntry? _entry;

  @override
  void initState() {
    super.initState();
    _fly = ref.read(shellDocsFlyProvider);
    _seenToken = _fly.flyToken;
    _fly.addListener(_onChange);
  }

  @override
  void didUpdateWidget(DocsFlyHost old) {
    super.didUpdateWidget(old);
    if (widget.currentIndex == DocsFlyHost.docsTab &&
        old.currentIndex != DocsFlyHost.docsTab) {
      _fly.clearBadge();
    }
  }

  void _onChange() {
    if (_fly.flyToken == _seenToken) return;
    _seenToken = _fly.flyToken;
    _start(_fly.snapshot);
  }

  void _start(File? snapshot) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    final target = _targetCenter();
    final screen = MediaQuery.sizeOf(context);
    if (snapshot == null ||
        overlay == null ||
        target == null ||
        !AuroraMotion.of(context).animates()) {
      _fly.land();
      return;
    }
    _entry?.remove();
    final a = context.aurora;
    final entry = OverlayEntry(
      builder: (_) => _FlyingPage(
        file: snapshot,
        from: Rect.fromCenter(
          center: screen.center(Offset.zero),
          width: a.of(AuroraMotionShell.flyStartWidth),
          height: a.of(AuroraMotionShell.flyStartHeight),
        ),
        to: target,
        onDone: () {
          _entry?.remove();
          _entry = null;
          if (mounted) _fly.land();
        },
      ),
    );
    _entry = entry;
    overlay.insert(entry);
  }

  Offset? _targetCenter() {
    final box = widget.iconKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  @override
  void dispose() {
    _fly.removeListener(_onChange);
    _entry?.remove();
    _entry = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The page in flight: shrinks toward [to] and fades near the end.
class _FlyingPage extends StatefulWidget {
  const _FlyingPage({
    required this.file,
    required this.from,
    required this.to,
    required this.onDone,
  });

  final File file;
  final Rect from;
  final Offset to;
  final VoidCallback onDone;

  @override
  State<_FlyingPage> createState() => _FlyingPageState();
}

class _FlyingPageState extends State<_FlyingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: AuroraMotionShell.flyDuration,
    );
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          final t = AuroraMotion.inn.transform(_c.value);
          final center = Offset.lerp(widget.from.center, widget.to, t)!;
          final scale = 1 - t * (1 - AuroraMotionShell.flyEndScale);
          final fade = ((1 - _c.value) / (1 - AuroraMotionShell.flyFadeFrom))
              .clamp(0.0, 1.0);
          return Stack(
            children: [
              Positioned.fromRect(
                rect: Rect.fromCenter(
                  center: center,
                  width: widget.from.width * scale,
                  height: widget.from.height * scale,
                ),
                child: Opacity(
                  opacity: fade,
                  child: ClipRRect(
                    borderRadius: AuroraRadius.sm,
                    child: Image(
                      image: ResizeImage(
                        FileImage(widget.file),
                        width: AuroraMotionShell.flySnapshotCacheWidth,
                      ),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          const ColoredBox(color: AuroraColors.paper),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
