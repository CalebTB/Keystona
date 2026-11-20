import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/arch/arch_geometry.dart';
import 'package:keystona/core/motion/arch/arch_painter.dart';
import 'package:keystona/core/theme/aurora_arch.dart';
import 'package:keystona/core/theme/aurora_colors.dart';

/// The arch at rest: five and three stones, on paper and on coral.
///   flutter test test/core/motion/arch --update-goldens
const _frame = Key('frame');

Widget _row() => RepaintBoundary(
      key: _frame,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: AuroraColors.paper,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (geometry, tone, bg) in [
                (ArchGeometry.full, ArchTone.paper, AuroraColors.paper),
                (ArchGeometry.full, ArchTone.coral, AuroraColors.coral),
                (ArchGeometry.threePiece, ArchTone.paper, AuroraColors.paper),
                (ArchGeometry.threePiece, ArchTone.coral, AuroraColors.coral),
              ])
                ColoredBox(
                  color: bg,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ArchMark(size: 96, tone: tone, geometry: geometry),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

void main() {
  testWidgets('arch at rest', (t) async {
    await t.pumpWidget(Center(child: _row()));
    await expectLater(
      find.byKey(_frame),
      matchesGoldenFile('../../../goldens/motion/arch_rest.png'),
    );
  });
}
