import 'dart:ui' show PathMetric;

import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_b.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_field_chrome.dart';

/// A value the user cannot edit: dashed box, grey text and a lock, with the
/// reason below ("TIED TO YOUR SIGN-IN ...").
class ProfileLockedField extends StatelessWidget {
  const ProfileLockedField({
    super.key,
    required this.label,
    required this.value,
    required this.helper,
  });

  final String label;
  final String value;
  final String helper;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuroraFieldLabel(label: label, isRequired: false),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        CustomPaint(
          foregroundPainter: _DashedBorderPainter(
            color: AuroraSettingsBColors.lockedBorder,
            dash: a.of(AuroraSettingsBSizes.dash),
            gap: a.of(AuroraSettingsBSizes.dashGap),
            radius: AuroraRadius.md,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: a.minControl(AuroraSizes.inputHeight),
            ),
            child: Padding(
              padding: a.symmetric(horizontal: AuroraSpacing.space6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraType.input.copyWith(
                        color: AuroraColors.inkSecondary,
                      ),
                    ),
                  ),
                  SizedBox(width: a.of(AuroraSpacing.space3)),
                  Icon(
                    CupertinoIcons.lock,
                    size: a.of(AuroraIconSizes.xs),
                    color: AuroraColors.inkSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        AuroraFieldHelper(text: helper),
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({
    required this.color,
    required this.dash,
    required this.gap,
    required this.radius,
  });

  final Color color;
  final double dash;
  final double gap;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = AuroraBorders.regular;
    final path = Path()..addRRect(radius.toRRect(Offset.zero & size));
    for (final PathMetric metric in path.computeMetrics()) {
      var at = 0.0;
      while (at < metric.length) {
        canvas.drawPath(metric.extractPath(at, at + dash), paint);
        at += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color || old.dash != dash || old.gap != gap;
}
