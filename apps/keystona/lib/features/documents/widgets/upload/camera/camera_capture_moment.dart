import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_motion.dart';

/// C4, in the camera: a soft shutter flash, then the captured page straightens
/// (450 ms) and fades away. It plays when [token] changes to a value above
/// zero, over the viewfinder only; the camera preview itself is never touched,
/// so it keeps its native frame rate. The fly into the Docs tab is not here.
///
/// Reduce Motion: a short crossfade of the page, no flash and no tilt.
class CameraCaptureMoment extends StatefulWidget {
  const CameraCaptureMoment({
    super.key,
    required this.page,
    required this.token,
  });

  /// The page just captured; null shows nothing.
  final File? page;

  /// Bumped on every capture (the page count works).
  final int token;

  @override
  State<CameraCaptureMoment> createState() => _CameraCaptureMomentState();
}

class _CameraCaptureMomentState extends State<CameraCaptureMoment>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  bool _flash = true;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this);
  }

  @override
  void didUpdateWidget(CameraCaptureMoment old) {
    super.didUpdateWidget(old);
    if (widget.token != old.token && widget.token > 0 && widget.page != null) {
      _play();
    }
  }

  void _play() {
    final motion = AuroraMotion.of(context);
    _flash = motion.animates();
    final shutter = _flash ? AuroraMotionUpload.scanShutter : Duration.zero;
    final straighten = motion.animates()
        ? AuroraMotionUpload.scanStraighten
        : AuroraMotion.fade;
    _c.duration = shutter + straighten + AuroraMotion.fade;
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.page;
    if (page == null) return const SizedBox.shrink();
    final animates = AuroraMotion.of(context).animates();
    final shutter = animates ? AuroraMotionUpload.scanShutter : Duration.zero;
    final straighten = animates
        ? AuroraMotionUpload.scanStraighten
        : AuroraMotion.fade;
    final total = shutter + straighten + AuroraMotion.fade;
    double at(Duration d) => d.inMicroseconds / total.inMicroseconds;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            if (_c.isDismissed || _c.isCompleted) {
              return const SizedBox.shrink();
            }
            final t = _c.value;
            final flashT = animates && shutter > Duration.zero
                ? (t / at(shutter)).clamp(0.0, 1.0)
                : 1.0;
            final flashOpacity =
                AuroraMotionUpload.scanShutterPeak *
                (1 - AuroraMotion.out.transform(flashT));
            final straightenT = ((t - at(shutter)) / at(straighten)).clamp(
              0.0,
              1.0,
            );
            final eased = AuroraMotion.out.transform(straightenT);
            final fadeOut =
                1 -
                ((t - at(shutter + straighten)) / at(AuroraMotion.fade)).clamp(
                  0.0,
                  1.0,
                );
            final tilt = animates ? 1 - eased : 0.0;
            final scale = animates
                ? AuroraMotionUpload.scanFromScale +
                      (AuroraMotionUpload.scanToScale -
                              AuroraMotionUpload.scanFromScale) *
                          eased
                : 1.0;
            return Stack(
              fit: StackFit.expand,
              children: [
                Opacity(
                  opacity: fadeOut,
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, AuroraMotionUpload.scanPerspective)
                      ..rotateX(AuroraMotionUpload.scanTiltX * tilt)
                      ..rotateZ(AuroraMotionUpload.scanTiltZ * tilt)
                      ..scaleByDouble(scale, scale, scale, 1),
                    child: Image.file(
                      page,
                      fit: BoxFit.cover,
                      cacheWidth: AuroraMotionUpload.scanPageCacheWidth,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
                if (_flash)
                  Opacity(
                    key: const ValueKey('shutter-flash'),
                    opacity: flashOpacity.clamp(0.0, 1.0),
                    child: const ColoredBox(color: AuroraColors.paper),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
