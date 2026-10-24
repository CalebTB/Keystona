import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Lays [labels].length options out in one row when the widest label (at the
/// current text scale) fits, else in two columns, so large text wraps the
/// grid instead of clipping a label. [builder] draws one option; it is given
/// an equal share of the row.
class PhaseOptionGrid extends StatelessWidget {
  const PhaseOptionGrid({
    super.key,
    required this.labels,
    required this.labelStyle,
    required this.gap,
    required this.optionPadding,
    required this.builder,
  });

  final List<String> labels;
  final TextStyle labelStyle;
  final double gap;

  /// Horizontal padding inside one option, counted when measuring.
  final double optionPadding;
  final Widget Function(BuildContext context, int index) builder;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        var widest = 0.0;
        for (final label in labels) {
          final painter = TextPainter(
            text: TextSpan(text: label, style: labelStyle),
            textDirection: Directionality.of(context),
            textScaler: scaler,
          )..layout();
          widest = math.max(widest, painter.width);
          painter.dispose();
        }
        final one = widest + 2 * optionPadding;
        final fitsOneRow =
            one * labels.length + gap * (labels.length - 1) <= box.maxWidth;
        final columns = fitsOneRow ? labels.length : (labels.length + 1) ~/ 2;
        final rows = (labels.length / columns).ceil();
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var r = 0; r < rows; r++) ...[
              if (r > 0) SizedBox(height: gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var c = 0; c < columns; c++) ...[
                      if (c > 0) SizedBox(width: gap),
                      Expanded(
                        child: r * columns + c < labels.length
                            ? builder(context, r * columns + c)
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
