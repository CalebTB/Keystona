// Renders the launch screen arch (A2's first frame) from ArchGeometry into
// ios/Runner/Assets.xcassets/LaunchArch.imageset at 1x, 2x and 3x.
//
//   flutter test tool/render_launch_arch_test.dart
//
// Not part of the normal suite (it lives in tool/, not test/).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/arch/arch_geometry.dart';
import 'package:keystona/core/motion/arch/arch_painter.dart';
import 'package:keystona/core/motion/launch/launch_frame.dart';
import 'package:keystona/core/theme/aurora_motion.dart';

void main() {
  test('render launch arch', () async {
    final dir = Directory('ios/Runner/Assets.xcassets/LaunchArch.imageset');
    final frame = LaunchFrame.still;
    for (final scale in [1, 2, 3]) {
      final edge = AuroraMotionLaunch.archSize * scale;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      ArchPainter(
        geometry: ArchGeometry.full,
        tone: LaunchFrame.tone,
        pose: frame.pose,
      ).paint(canvas, Size.square(edge));
      final image = await recorder
          .endRecording()
          .toImage(edge.round(), edge.round());
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      final name = scale == 1 ? 'LaunchArch.png' : 'LaunchArch@${scale}x.png';
      File('${dir.path}/$name').writeAsBytesSync(bytes.buffer.asUint8List());
    }
  });
}
