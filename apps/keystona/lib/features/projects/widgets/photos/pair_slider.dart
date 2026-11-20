import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../models/project_photo.dart';
import '../../services/pair_draft.dart';
import 'pair_knob.dart';
import 'photo_image.dart';
import 'photo_tag_pill.dart';
import '../../../../core/theme/aurora_motion.dart';

/// Before / after preview: drag anywhere to move the lime divider (Slide), or
/// blend the two photos (Fade). The after shows to the right of the divider.
/// Nothing is saved from here: it is a look, not an alignment.
class PairSlider extends StatelessWidget {
  const PairSlider({
    super.key,
    required this.before,
    required this.after,
    required this.position,
    required this.onPosition,
    required this.beforeLabel,
    required this.afterLabel,
    this.mode = PairPreviewMode.slide,
    this.fade = AuroraPhotosSizes.fadeStart,
    this.pillSize = PhotoPillSize.large,
    this.knobSize = AuroraPhotosSizes.knob,
    this.semanticLabel,
    this.fit = BoxFit.cover,
  });

  final ProjectPhoto before;
  final ProjectPhoto after;

  /// Divider position, 0 (all after) to 1 (all before).
  final double position;
  final ValueChanged<double> onPosition;
  final String beforeLabel;
  final String afterLabel;
  final PairPreviewMode mode;

  /// Fade mode: how much of the after shows, 0 to 100.
  final double fade;
  final PhotoPillSize pillSize;
  final double knobSize;
  final String? semanticLabel;
  final BoxFit fit;

  bool get _slide => mode == PairPreviewMode.slide;

  double _clamp(double v) => v.clamp(0.0, 1.0);

  String _percent(double p) => '${(p * AuroraPhotosSizes.fadeMax).round()}%';

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        void moveTo(double dx) {
          if (_slide && w > 0) onPosition(_clamp(dx / w));
        }

        final inset = a.of(AuroraSpacing.space5);
        final line = a.of(AuroraPhotosSizes.lineWidth);
        final knob = a.of(knobSize);
        final x = position * w;
        final hideBefore = _slide
            ? position < AuroraPhotosSizes.labelHideLow
            : fade > AuroraPhotosSizes.fadeDimHigh;
        final hideAfter = _slide
            ? position > AuroraPhotosSizes.labelHideHigh
            : fade < AuroraPhotosSizes.fadeDimLow;
        return Focus(
          onKeyEvent: (_, e) {
            if (e is! KeyDownEvent || !_slide) return KeyEventResult.ignored;
            if (e.logicalKey == LogicalKeyboardKey.arrowLeft) {
              onPosition(_clamp(position - AuroraPhotosSizes.keyStep));
              return KeyEventResult.handled;
            }
            if (e.logicalKey == LogicalKeyboardKey.arrowRight) {
              onPosition(_clamp(position + AuroraPhotosSizes.keyStep));
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: Semantics(
            slider: true,
            label: semanticLabel,
            value: _percent(position),
            increasedValue: _percent(_clamp(position + AuroraPhotosSizes.keyStep)),
            decreasedValue: _percent(_clamp(position - AuroraPhotosSizes.keyStep)),
            onIncrease: () => onPosition(_clamp(position + AuroraPhotosSizes.keyStep)),
            onDecrease: () => onPosition(_clamp(position - AuroraPhotosSizes.keyStep)),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => moveTo(d.localPosition.dx),
              onHorizontalDragStart: (d) => moveTo(d.localPosition.dx),
              onHorizontalDragUpdate: (d) => moveTo(d.localPosition.dx),
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PhotoImage(url: before.signedUrl, cacheKey: before.storagePath, fit: fit),
                    if (_slide)
                      ClipRect(
                        clipper: _AfterClipper(position),
                        child: PhotoImage(url: after.signedUrl, cacheKey: after.storagePath, fit: fit),
                      )
                    else
                      Opacity(
                        opacity: fade / AuroraPhotosSizes.fadeMax,
                        child: PhotoImage(url: after.signedUrl, cacheKey: after.storagePath, fit: fit),
                      ),
                    Positioned(
                      left: inset,
                      top: inset,
                      child: _FadingLabel(
                        hidden: hideBefore,
                        dim: !_slide,
                        child: PhotoTagPill(tag: PhotoTag.before, label: beforeLabel, size: pillSize),
                      ),
                    ),
                    Positioned(
                      right: inset,
                      top: inset,
                      child: _FadingLabel(
                        hidden: hideAfter,
                        dim: !_slide,
                        child: PhotoTagPill(tag: PhotoTag.after, label: afterLabel, size: pillSize),
                      ),
                    ),
                    if (_slide) ...[
                      Positioned(
                        left: x - line * AuroraPhotosSizes.half,
                        top: 0,
                        bottom: 0,
                        width: line,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            color: AuroraColors.lime,
                            border: Border.symmetric(
                              vertical: BorderSide(
                                color: AuroraPhotosColors.handleRing,
                                width: AuroraBorders.hairline,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: x - knob * AuroraPhotosSizes.half,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: PairKnob(size: knobSize, iconSize: AuroraPhotosSizes.knobIcon),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A corner pill that fades out when the divider or blend covers its photo.
class _FadingLabel extends StatelessWidget {
  const _FadingLabel({required this.hidden, required this.dim, required this.child});

  final bool hidden;

  /// Fade mode dims the label instead of hiding it.
  final bool dim;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: !hidden ? 1 : (dim ? AuroraPhotosOpacity.labelDim : 0),
      duration: AuroraMotion.fade,
      curve: AuroraMotion.out,
      child: child,
    );
  }
}

/// Keeps the part of the child to the right of [position] (a fraction).
class _AfterClipper extends CustomClipper<Rect> {
  const _AfterClipper(this.position);

  final double position;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(size.width * position, 0, size.width, size.height);

  @override
  bool shouldReclip(_AfterClipper old) => old.position != position;
}
