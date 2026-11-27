import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/motion/motion_flags.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_shadows.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../models/document.dart';
import '../../providers/document_detail_provider.dart';
import 'peek_preview_page.dart';

/// D3: the preview that grows out of a row over a blurred list.
///
/// Driven from outside by [PeekOverlayController]: `dismiss` shrinks it back
/// into the row, `pop` grows it to full screen and calls [onPopped].
///
/// One `BackdropFilter` (sigma at most 12). With the blur flag off a dim
/// scrim replaces it. The blur never sits inside a scrolling list: this is a
/// root-overlay layer.
class PeekOverlay extends ConsumerStatefulWidget {
  const PeekOverlay({
    super.key,
    required this.controller,
    required this.documentId,
    required this.title,
    required this.rowRect,
    required this.onClosed,
    required this.onPopped,
  });

  final PeekOverlayController controller;
  final String documentId;
  final String title;

  /// The row's rectangle in global coordinates.
  final Rect rowRect;

  /// The overlay finished shrinking (or was cut): remove it.
  final VoidCallback onClosed;

  /// The overlay reached full screen, with the loaded document if any.
  final ValueChanged<Document?> onPopped;

  @override
  ConsumerState<PeekOverlay> createState() => _PeekOverlayState();
}

/// Lets the gesture that opened the peek close or pop it.
class PeekOverlayController {
  _PeekOverlayState? _state;

  void dismiss() => _state?._dismiss();
  void pop() => _state?._pop();

  /// Remove at once, no motion (app backgrounded, S5).
  void cut() => _state?._cut();
}

class _PeekOverlayState extends ConsumerState<PeekOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: AuroraMotionDocs.peekGrow,
  );
  late final AnimationController _scrim = AnimationController(
    vsync: this,
    duration: AuroraMotionDocs.peekScrimIn,
  );
  late final AnimationController _full = AnimationController(
    vsync: this,
    duration: AuroraMotionDocs.peekPop,
  );
  late final AnimationController _caption = AnimationController(
    vsync: this,
    duration: AuroraMotionDocs.peekCaption,
  );
  bool _closing = false;
  bool _popping = false;

  @override
  void initState() {
    super.initState();
    widget.controller._state = this;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _closing) return;
      final motion = AuroraMotion.of(context);
      if (!motion.animates()) {
        // Reduce Motion: the preview crossfades in place of the grow.
        _open.duration = motion.duration(AuroraMotion.fade);
      }
      _open.forward().then((_) {
        if (mounted && !_closing) _caption.forward();
      });
      _scrim.forward();
    });
  }

  void _dismiss() {
    if (_closing || _popping || !mounted) return;
    _closing = true;
    final motion = AuroraMotion.of(context);
    _caption.value = 0;
    _scrim.duration = motion.duration(AuroraMotionDocs.peekShrink);
    _open.duration = motion.duration(AuroraMotionDocs.peekShrink);
    _scrim.reverse();
    _open.reverse().then((_) {
      if (mounted) widget.onClosed();
    });
  }

  void _pop() {
    if (_closing || _popping || !mounted) return;
    _popping = true;
    final motion = AuroraMotion.of(context);
    _full.duration = motion.duration(AuroraMotionDocs.peekPop);
    _scrim.duration = motion.duration(AuroraMotionDocs.peekPop);
    _scrim.reverse();
    _full.forward().then((_) {
      if (!mounted) return;
      widget.onPopped(
        ref.read(documentDetailProvider(widget.documentId)).value,
      );
    });
  }

  void _cut() {
    if (!mounted) return;
    _closing = true;
    widget.onClosed();
  }

  @override
  void dispose() {
    if (widget.controller._state == this) widget.controller._state = null;
    _open.dispose();
    _scrim.dispose();
    _full.dispose();
    _caption.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final screen = MediaQuery.sizeOf(context);
    final motion = AuroraMotion.of(context);
    final blur = motion.groupEnabled(MotionGroup.blur);
    final doc = ref.watch(documentDetailProvider(widget.documentId)).value;

    final peekW = screen.width * AuroraMotionDocs.peekWidthFraction;
    final peekH = a.of(AuroraMotionDocs.peekHeight);
    final peek = Rect.fromLTWH(
      (screen.width - peekW) / 2,
      (screen.height - peekH) / 2,
      peekW,
      peekH,
    );
    final full = Offset.zero & screen;
    final growCurve = motion.animates()
        ? AuroraMotion.overshoot
        : AuroraMotion.out;

    return Material(
      type: MaterialType.transparency,
      child: AnimatedBuilder(
        animation: Listenable.merge([_open, _scrim, _full, _caption]),
        builder: (context, _) {
          final open = _closing
              ? AuroraMotionDocs.peekShrinkCurve.transform(_open.value)
              : growCurve.transform(_open.value);
          final toPeek = Rect.lerp(widget.rowRect, peek, open)!;
          final fullT = AuroraMotion.out.transform(_full.value);
          final rect = Rect.lerp(toPeek, full, fullT)!;
          final radius = ui.lerpDouble(
            ui.lerpDouble(
              AuroraMotionDocs.peekRowRadius,
              AuroraMotionDocs.peekRadius,
              open,
            )!,
            AuroraMotionDocs.peekFullRadius,
            fullT,
          )!;
          final scrim = AuroraMotion.out.transform(_scrim.value);
          return Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: scrim,
                    child: blur
                        ? BackdropFilter(
                            filter: ui.ImageFilter.blur(
                              sigmaX: AuroraMotionDocs.peekBlurSigma,
                              sigmaY: AuroraMotionDocs.peekBlurSigma,
                            ),
                            child: const SizedBox.expand(),
                          )
                        : ColoredBox(
                            color: AuroraColors.ink.withValues(
                              alpha: AuroraMotionDocs.peekScrimOpacity,
                            ),
                            child: const SizedBox.expand(),
                          ),
                  ),
                ),
              ),
              Positioned.fromRect(
                rect: rect,
                child: IgnorePointer(
                  child: Semantics(
                    label: 'Preview of ${widget.title}',
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(radius),
                        boxShadow: AuroraShadows.modal,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(radius),
                        child: doc == null
                            ? const PeekPlaceholderPage()
                            : PeekPreviewPage(
                                document: doc,
                                size: Size(peekW, peekH),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: peek.left,
                right: screen.width - peek.right,
                top: peek.bottom + a.of(AuroraSpacing.space5),
                child: IgnorePointer(
                  child: Opacity(
                    opacity: _caption.value * (1 - fullT),
                    child: Column(
                      children: [
                        Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AuroraType.rowTitle.copyWith(
                            color: AuroraColors.ink,
                          ),
                        ),
                        if ((doc?.pageCount ?? 0) > 0)
                          Text(
                            doc!.pageCount == 1
                                ? '1 page'
                                : '${doc.pageCount} pages',
                            style: AuroraType.meta,
                          ),
                      ],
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
