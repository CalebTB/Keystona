import 'dart:math' as math;
import 'dart:ui';

/// A label that wants to sit at [topLeft].
typedef ChartLabelRequest = ({Size size, Offset topLeft});

/// Places the chart's floating labels (store-trip amounts, "TODAY", the budget
/// cap) so they stay inside the chart, clear of each other and clear of the
/// dots.
abstract final class BudgetChartLabels {
  /// How far a label slides per try, in logical px.
  static const double _step = 2;

  /// Places [labels] in order (earlier ones win their preferred spot). Each
  /// keeps [gap] clear of [obstacles] and of the labels placed before it. A
  /// label first slides left along its row (then right), then drops to the
  /// next row; when nothing is free it keeps its clamped preferred spot.
  static List<Rect> place({
    required Rect bounds,
    required List<Rect> obstacles,
    required List<ChartLabelRequest> labels,
    required double gap,
  }) {
    final placed = <Rect>[];
    for (final l in labels) {
      final w = l.size.width;
      final h = l.size.height;
      final maxLeft = math.max(bounds.left, bounds.right - w);
      final maxTop = math.max(bounds.top, bounds.bottom - h);
      final x0 = l.topLeft.dx.clamp(bounds.left, maxLeft);
      final y0 = l.topLeft.dy.clamp(bounds.top, maxTop);
      Rect? pick;
      for (var y = y0; y <= maxTop && pick == null; y += h + gap) {
        final xs = <double>[
          for (var x = x0; x >= bounds.left; x -= _step) x,
          for (var x = x0 + _step; x <= maxLeft; x += _step) x,
        ];
        for (final x in xs) {
          final r = Rect.fromLTWH(x, y, w, h);
          if (_free(r, obstacles, placed, gap)) {
            pick = r;
            break;
          }
        }
      }
      placed.add(pick ?? Rect.fromLTWH(x0, y0, w, h));
    }
    return placed;
  }

  static bool _free(Rect r, List<Rect> a, List<Rect> b, double gap) {
    final padded = r.inflate(gap);
    for (final o in a) {
      if (padded.overlaps(o)) return false;
    }
    for (final o in b) {
      if (padded.overlaps(o)) return false;
    }
    return true;
  }
}
