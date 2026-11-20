import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_colors.dart';
import 'package:keystona/core/theme/aurora_report_d.dart';
import 'package:keystona/features/report/services/pair_image_composer.dart';

Future<Uint8List> _solidPng(Color color, {int w = 40, int h = 60}) async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(
    Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    Paint()..color = color,
  );
  final image = await recorder.endRecording().toImage(w, h);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

Future<Color> _pixel(Uint8List png, int x, int y) async {
  final codec = await ui.instantiateImageCodec(png);
  final image = (await codec.getNextFrame()).image;
  final data = (await image.toByteData())!;
  final i = (y * image.width + x) * 4;
  return Color.fromARGB(
    data.getUint8(i + 3),
    data.getUint8(i),
    data.getUint8(i + 1),
    data.getUint8(i + 2),
  );
}

void main() {
  testWidgets('composes two halves with a gutter and both badges', (t) async {
    await t.runAsync(() async {
      final before = await _solidPng(AuroraColors.ink);
      final after = await _solidPng(AuroraColors.cobalt, w: 90, h: 30);
      final out = await PairImageComposer.compose(
        before: before,
        after: after,
        beforeLabel: 'BEFORE',
        afterLabel: 'AFTER',
      );
      final expectedWidth = (AuroraReportD.halfWidth * 2 + AuroraReportD.gutter)
          .round();
      expect(out.width, expectedWidth);
      expect(out.height, AuroraReportD.halfHeight.round());

      // Photos fill each half (cover): ink left, cobalt right.
      final midY = out.height ~/ 2;
      expect(await _pixel(out.png, 100, midY), AuroraColors.ink);
      expect(
        await _pixel(out.png, expectedWidth - 100, midY),
        AuroraColors.cobalt,
      );
      // The gutter is paper.
      final gutterX = AuroraReportD.halfWidth.round() + 4;
      expect(await _pixel(out.png, gutterX, midY), AuroraColors.paper);

      // BEFORE badge is a paper pill at the left half's top-left corner,
      // AFTER a lime pill at the right half's.
      final y = (AuroraReportD.badgeInset + 36).round();
      final beforeX = (PairImageComposer.beforeBadgeLeft + 14).round();
      final afterX = (PairImageComposer.afterBadgeLeft + 14).round();
      expect(await _pixel(out.png, beforeX, y), AuroraColors.paper);
      expect(await _pixel(out.png, afterX, y), AuroraColors.lime);
    });
  });

  testWidgets('a photo that cannot be decoded leaves a plain cell', (t) async {
    await t.runAsync(() async {
      final good = await _solidPng(AuroraColors.ink);
      final out = await PairImageComposer.compose(
        before: Uint8List.fromList([1, 2, 3]),
        after: good,
        beforeLabel: 'BEFORE',
        afterLabel: 'AFTER',
      );
      expect(out.width, PairImageComposer.width);
      expect(out.png, isNotEmpty);
    });
  });
}
