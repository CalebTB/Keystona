import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_report_c.dart';

/// Draws the QR for [data] to a PNG (no widget needed).
typedef QrPngBuilder = Future<Uint8List> Function(String data);

/// A paper-white square with the QR and a quiet zone, so it reads on any
/// background it is shared into.
Future<Uint8List> qrPngFor(String data) async {
  const side = AuroraReportC.qrExport;
  const quiet = AuroraReportC.qrExportQuiet;
  final painter = QrPainter(
    data: data,
    version: QrVersions.auto,
    eyeStyle: const QrEyeStyle(
      eyeShape: QrEyeShape.square,
      color: AuroraColors.ink,
    ),
    dataModuleStyle: const QrDataModuleStyle(
      dataModuleShape: QrDataModuleShape.square,
      color: AuroraColors.ink,
    ),
  );
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawRect(
      const ui.Rect.fromLTWH(0, 0, side, side),
      ui.Paint()..color = AuroraColors.paper,
    )
    ..translate(quiet, quiet);
  painter.paint(canvas, const ui.Size(side - 2 * quiet, side - 2 * quiet));
  final image = await recorder.endRecording().toImage(
    side.toInt(),
    side.toInt(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return bytes!.buffer.asUint8List();
}
