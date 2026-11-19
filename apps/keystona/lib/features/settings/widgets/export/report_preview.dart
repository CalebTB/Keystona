import 'package:flutter/widgets.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_c.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../settings_copy.dart';

/// Decorative thumbnail of the Home History Report page.
class ReportPreview extends StatelessWidget {
  const ReportPreview({super.key});

  /// Widths of the three placeholder rules, as a share of the page.
  static const List<double> _rules = [0.9, 0.7, 0.8];

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSettingsCSizes.previewGap));
    // A fixed-aspect thumbnail: its tiny labels must not follow the text scale.
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: SizedBox(
          width: a.of(AuroraSettingsCSizes.previewWidth),
          child: AspectRatio(
            aspectRatio: AuroraSettingsCSizes.previewAspect,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AuroraColors.paper,
                borderRadius: AuroraRadius.sm,
                boxShadow: AuroraSettingsCShadows.preview,
                border: Border.all(
                  color: AuroraColors.inkBorder,
                  width: AuroraBorders.regular,
                ),
              ),
              child: Padding(
                padding: a.all(AuroraSettingsCSizes.previewPad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: a.of(AuroraSettingsCSizes.previewLogo),
                          height: a.of(AuroraSettingsCSizes.previewLogo),
                          decoration: const BoxDecoration(
                            color: AuroraColors.coral,
                            borderRadius: AuroraRadius.xs,
                          ),
                        ),
                        SizedBox(width: a.of(AuroraSpacing.space1)),
                        Text(
                          SettingsDataCopy.exportBrand,
                          style: AuroraSettingsCType.previewBrand,
                        ),
                      ],
                    ),
                    gap,
                    Text(
                      SettingsDataCopy.reportPreviewTitle,
                      style: AuroraSettingsCType.previewTitle,
                    ),
                    gap,
                    SizedBox(
                      height: a.of(AuroraSettingsCSizes.previewGrid),
                      width: double.infinity,
                      child: const CustomPaint(painter: _GridPainter()),
                    ),
                    for (final share in _rules) ...[
                      gap,
                      FractionallySizedBox(
                        widthFactor: share,
                        child: Container(
                          height: a.of(AuroraSettingsCSizes.previewRule),
                          decoration: const BoxDecoration(
                            color: AuroraSettingsCColors.previewRule,
                            borderRadius: AuroraRadius.xs,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    Row(
                      spacing: a.of(AuroraSpacing.space1) * 0.75,
                      children: const [
                        Expanded(child: _Swatch(fill: AuroraColors.lime)),
                        Expanded(child: _Swatch(ring: AuroraColors.cobalt)),
                        Expanded(
                          child: _Swatch(ring: AuroraColors.inkBorderStrong),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({this.fill, this.ring});

  final Color? fill;
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: context.aurora.of(AuroraSettingsCSizes.previewChip),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: AuroraRadius.xs,
        border: ring == null
            ? null
            : Border.all(color: ring!, width: AuroraBorders.regular),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AuroraSettingsCColors.previewGrid
      ..strokeWidth = AuroraBorders.regular;
    const cell = AuroraSettingsCSizes.previewGridCell;
    for (var x = 0.0; x <= size.width; x += cell) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y <= size.height; y += cell) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => false;
}
