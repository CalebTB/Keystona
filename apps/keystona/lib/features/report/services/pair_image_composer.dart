import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_report_d.dart';

/// The shared before / after picture.
class ComposedPair {
  const ComposedPair({
    required this.png,
    required this.width,
    required this.height,
  });

  final Uint8List png;
  final int width;
  final int height;
}

/// Puts a project's before and after photos side by side with BEFORE / AFTER
/// badges, for sharing as one image. Re-encoding drops every EXIF tag (GPS
/// included).
abstract final class PairImageComposer {
  static int get width =>
      (AuroraReportD.halfWidth * 2 + AuroraReportD.gutter).round();
  static int get height => AuroraReportD.halfHeight.round();

  static Future<ComposedPair> compose({
    required Uint8List before,
    required Uint8List after,
    required String beforeLabel,
    required String afterLabel,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const half = Size(AuroraReportD.halfWidth, AuroraReportD.halfHeight);
    canvas.drawRect(
      Offset.zero & Size(width.toDouble(), height.toDouble()),
      Paint()..color = AuroraColors.paper,
    );
    await _paintHalf(canvas, before, Offset.zero, half);
    await _paintHalf(
      canvas,
      after,
      const Offset(AuroraReportD.halfWidth + AuroraReportD.gutter, 0),
      half,
    );
    _badge(canvas, beforeLabel, Offset.zero, after: false);
    _badge(
      canvas,
      afterLabel,
      const Offset(AuroraReportD.halfWidth + AuroraReportD.gutter, 0),
      after: true,
    );
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return ComposedPair(
        png: data!.buffer.asUint8List(),
        width: width,
        height: height,
      );
    } finally {
      image.dispose();
      picture.dispose();
    }
  }

  /// Draws [bytes] cover-fit into the cell at [origin]; a photo that cannot be
  /// decoded leaves a grey cell.
  static Future<void> _paintHalf(
    Canvas canvas,
    Uint8List bytes,
    Offset origin,
    Size cell,
  ) async {
    final cellRect = origin & cell;
    canvas.drawRect(
      cellRect,
      Paint()
        ..color = Color.lerp(
          AuroraColors.paper,
          AuroraColors.ink,
          AuroraReportD.missingPhotoInk,
        )!,
    );
    ui.Image? image;
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      buffer.dispose();
      // Decode no larger than the cell needs (cover), so a 12 MP photo never
      // sits in memory at full size. Never upscale: a small photo decodes at
      // its own size and the canvas stretches it.
      final cover = [
        cell.width / descriptor.width,
        cell.height / descriptor.height,
      ].reduce((a, b) => a > b ? a : b);
      final scale = cover < 1 ? cover : 1.0;
      final codec = await descriptor.instantiateCodec(
        targetWidth: (descriptor.width * scale).ceil(),
        targetHeight: (descriptor.height * scale).ceil(),
      );
      image = (await codec.getNextFrame()).image;
      codec.dispose();
      descriptor.dispose();
    } catch (_) {
      return;
    }
    final src = Size(image.width.toDouble(), image.height.toDouble());
    final fitted = applyBoxFit(BoxFit.cover, src, cell);
    final srcRect = Alignment.center.inscribe(fitted.source, Offset.zero & src);
    final dstRect = Alignment.center.inscribe(fitted.destination, cellRect);
    canvas.drawImageRect(
      image,
      srcRect,
      dstRect,
      Paint()..filterQuality = FilterQuality.high,
    );
    image.dispose();
  }

  /// BEFORE: paper pill, ink text. AFTER: lime pill, olive text (the app's
  /// pair pills).
  static void _badge(
    Canvas canvas,
    String label,
    Offset origin, {
    required bool after,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontSize: AuroraReportD.badgeFont,
          fontWeight: AuroraReportD.badgeWeight,
          letterSpacing: AuroraReportD.badgeLetterSpacing,
          color: after ? AuroraColors.olive : AuroraColors.ink,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final box = Rect.fromLTWH(
      origin.dx + AuroraReportD.badgeInset,
      origin.dy + AuroraReportD.badgeInset,
      painter.width + AuroraReportD.badgePadH * 2,
      painter.height + AuroraReportD.badgePadV * 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, Radius.circular(box.height)),
      Paint()..color = after ? AuroraColors.lime : AuroraColors.paper,
    );
    painter.paint(
      canvas,
      Offset(
        box.left + AuroraReportD.badgePadH,
        box.top + AuroraReportD.badgePadV,
      ),
    );
    painter.dispose();
  }

  /// Where the badges land, for tests: the left edge of each badge in the
  /// composed image.
  static double get beforeBadgeLeft => AuroraReportD.badgeInset;
  static double get afterBadgeLeft =>
      AuroraReportD.halfWidth + AuroraReportD.gutter + AuroraReportD.badgeInset;
}
