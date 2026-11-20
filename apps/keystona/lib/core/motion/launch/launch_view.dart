import 'package:flutter/widgets.dart';

import '../../theme/aurora_arch.dart';
import '../../theme/aurora_auth.dart';
import '../../theme/aurora_colors.dart';
import '../../theme/aurora_motion.dart';
import '../arch/arch_geometry.dart';
import '../arch/arch_painter.dart';
import 'launch_frame.dart';

/// One frame of A1 or A2 as a full-screen coral cover: the arch (and, for
/// A1, the wordmark and ring) over a coral field. Drawn from a
/// [LaunchFrame], so it is the same widget for the live animation, the
/// gallery and goldens.
class LaunchCover extends StatelessWidget {
  const LaunchCover({
    super.key,
    required this.frame,
    required this.wordmark,
    this.tagline,
  });

  final LaunchFrame frame;
  final String wordmark;

  /// The line under the wordmark (A1); none when null.
  final String? tagline;

  @override
  Widget build(BuildContext context) {
    final geometry = ArchGeometry.full;
    // Zoom around the middle of the opening, not the box.
    final centre = Alignment(
      (geometry.center.dx - AuroraArch.viewBox / 2) / (AuroraArch.viewBox / 2),
      (geometry.center.dy - AuroraArch.viewBox / 2) / (AuroraArch.viewBox / 2),
    );
    final line = tagline;
    return Opacity(
      opacity: frame.coralOpacity.clamp(0.0, 1.0),
      child: ColoredBox(
        color: AuroraColors.coral,
        child: SizedBox.expand(
          child: ClipRect(
            // The cover sits above the app's Navigator and Material, so give
            // its text a clean base style (no debug underline).
            child: DefaultTextStyle(
              style: const TextStyle(),
              child: CustomMultiChildLayout(
                delegate: _GroupLayout(frame),
                children: [
                  LayoutId(
                    id: _Part.arch,
                    child: Opacity(
                      opacity: frame.archOpacity.clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: frame.archScale,
                        alignment: centre,
                        child: SizedBox.square(
                          dimension: AuroraMotionLaunch.archSize,
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: ArchPainter(
                                geometry: geometry,
                                tone: LaunchFrame.tone,
                                pose: frame.pose,
                              ),
                              foregroundPainter: _RingPainter(frame, geometry),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  LayoutId(
                    id: _Part.wordmark,
                    child: Opacity(
                      opacity: frame.wordmarkOpacity.clamp(0.0, 1.0),
                      child: Text(
                        wordmark,
                        maxLines: 1,
                        style: AuroraAuthType.launchWordmark,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  if (line != null)
                    LayoutId(
                      id: _Part.tagline,
                      child: Opacity(
                        opacity: frame.taglineOpacity.clamp(0.0, 1.0),
                        child: Text(
                          line,
                          maxLines: 1,
                          style: AuroraAuthType.launchTagline,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _Part { arch, wordmark, tagline }

/// Places the arch alone at the screen centre (the launch screen), or the
/// arch, wordmark and tagline as one centred column (board MoFirstLaunch).
/// The words are always laid out, so the column never jumps as they appear.
class _GroupLayout extends MultiChildLayoutDelegate {
  _GroupLayout(this.frame);

  final LaunchFrame frame;

  @override
  void performLayout(Size size) {
    final loose = BoxConstraints.loose(size);
    final arch = layoutChild(_Part.arch, loose);
    final word = layoutChild(_Part.wordmark, loose);
    final tag = hasChild(_Part.tagline)
        ? layoutChild(_Part.tagline, loose)
        : Size.zero;
    const gap = AuroraMotionLaunch.groupGap;
    final column =
        arch.height +
        gap +
        word.height +
        (hasChild(_Part.tagline) ? gap + tag.height : 0);
    final archTop = frame.grouped
        ? (size.height - column) / 2
        : (size.height - arch.height) / 2;
    final groupTop = (size.height - column) / 2;
    positionChild(_Part.arch, Offset((size.width - arch.width) / 2, archTop));
    final wordTop = groupTop + arch.height + gap;
    positionChild(
      _Part.wordmark,
      Offset((size.width - word.width) / 2, wordTop + frame.wordmarkRise),
    );
    if (hasChild(_Part.tagline)) {
      positionChild(
        _Part.tagline,
        Offset(
          (size.width - tag.width) / 2,
          wordTop + word.height + gap + frame.taglineRise,
        ),
      );
    }
  }

  @override
  bool shouldRelayout(_GroupLayout old) =>
      old.frame.grouped != frame.grouped ||
      old.frame.wordmarkRise != frame.wordmarkRise ||
      old.frame.taglineRise != frame.taglineRise;
}

/// The ring that leaves the keystone as it locks (A1).
class _RingPainter extends CustomPainter {
  const _RingPainter(this.frame, this.geometry);

  final LaunchFrame frame;
  final ArchGeometry geometry;

  @override
  void paint(Canvas canvas, Size size) {
    if (frame.ringOpacity <= 0) return;
    final k = size.shortestSide / AuroraArch.viewBox;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AuroraMotionLaunch.ringStroke * k
      ..color = AuroraColors.paper.withValues(alpha: frame.ringOpacity);
    canvas.drawCircle(
      geometry.keystoneBounds.center * k,
      AuroraMotionLaunch.ringRadius * frame.ringScale * k,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.frame != frame;
}
