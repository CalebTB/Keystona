import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Which spec §3 gate a scenario enforces. Pass `--dart-define=MOTION_GATE=`:
///   `60hz`      the 60 Hz baseline (iPhone 11): no frame over 16 ms and at
///               most one over 12 ms, build and raster each.
///   `promotion` ProMotion: p95 of build + raster under 8 ms.
///   `report`    (default) only print the numbers.
const String kMotionGate = String.fromEnvironment(
  'MOTION_GATE',
  defaultValue: 'report',
);

/// Numbers for one scenario, for both device classes.
class MotionPerf {
  const MotionPerf({
    required this.name,
    required this.frames,
    required this.worstBuildMs,
    required this.worstRasterMs,
    required this.over16Ms,
    required this.over12Ms,
    required this.p95TotalMs,
  });

  final String name;
  final int frames;
  final double worstBuildMs;
  final double worstRasterMs;

  /// Frames whose build OR raster took over 16 ms.
  final int over16Ms;

  /// Frames whose build OR raster took over 12 ms.
  final int over12Ms;

  /// 95th percentile of build + raster per frame.
  final double p95TotalMs;

  /// §3, 60 Hz baseline.
  bool get passes60Hz => over16Ms == 0 && over12Ms <= 1;

  /// §3, ProMotion.
  bool get passesProMotion => p95TotalMs < 8;

  @override
  String toString() =>
      'MOTION_PERF $name: $frames frames | '
      '60 Hz: worst build ${worstBuildMs.toStringAsFixed(1)} ms, '
      'worst raster ${worstRasterMs.toStringAsFixed(1)} ms, '
      '$over16Ms over 16 ms, $over12Ms over 12 ms '
      '=> ${passes60Hz ? 'PASS' : 'FAIL'} | '
      'ProMotion: p95 build+raster ${p95TotalMs.toStringAsFixed(1)} ms '
      '(gate 8 ms) => ${passesProMotion ? 'PASS' : 'FAIL'}';
}

/// Runs [driver] while collecting frame timings
/// (`IntegrationTestWidgetsFlutterBinding.watchPerformance`), prints the
/// 60 Hz and ProMotion numbers from spec §3, and enforces the gate chosen by
/// [kMotionGate]. Run in profile mode on a real device (`make motion-perf`).
///
/// [driver] runs once unmeasured first (Caleb, Nov 26): the first frame of
/// each new surface pays a one-off pipeline cost on Impeller (28-31 ms for
/// the first sheet and dialog on an iPhone 17 Pro Max), so the gate measures
/// steady-state motion. The first-open hitch is tracked in FOLLOW_UPS.
/// [driver] must leave the screen as it found it.
Future<MotionPerf> runMotionScenario(
  IntegrationTestWidgetsFlutterBinding binding,
  String name,
  Future<void> Function() driver,
) async {
  await driver();
  await binding.watchPerformance(driver, reportKey: name);
  final summary = binding.reportData![name] as Map<String, dynamic>;
  final build = (summary['frame_build_times'] as List<dynamic>).cast<int>();
  final raster = (summary['frame_rasterizer_times'] as List<dynamic>)
      .cast<int>();
  final n = math.min(build.length, raster.length);

  var over16 = 0;
  var over12 = 0;
  final totals = <int>[];
  for (var i = 0; i < n; i++) {
    final worst = math.max(build[i], raster[i]);
    if (worst > 16000) over16++;
    if (worst > 12000) over12++;
    totals.add(build[i] + raster[i]);
  }
  totals.sort();
  final p95 = n == 0 ? 0 : totals[math.min(n - 1, (n * 0.95).ceil() - 1)];

  final perf = MotionPerf(
    name: name,
    frames: n,
    worstBuildMs: (summary['worst_frame_build_time_millis'] as num).toDouble(),
    worstRasterMs: (summary['worst_frame_rasterizer_time_millis'] as num)
        .toDouble(),
    over16Ms: over16,
    over12Ms: over12,
    p95TotalMs: p95 / 1000,
  );
  debugPrint(perf.toString());
  if (!kProfileMode && !kReleaseMode) {
    debugPrint(
      'MOTION_PERF $name: debug build, numbers are not meaningful. '
      'Use profile mode on a device.',
    );
  }

  switch (kMotionGate) {
    case '60hz':
      expect(perf.passes60Hz, isTrue, reason: perf.toString());
    case 'promotion':
      expect(perf.passesProMotion, isTrue, reason: perf.toString());
  }
  return perf;
}
