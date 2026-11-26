import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../home_copy.dart';

/// Date eyebrow, greeting, subtitle and the notifications bell.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.eyebrow,
    required this.greeting,
    required this.onBell,
    this.subtitle,
    this.subtitleUrgent = false,
    this.hasUnread = false,
    this.trailing,
  });

  /// "SUN · OCT 4".
  final String eyebrow;

  /// "Good morning, Caleb."
  final String greeting;

  /// Null or empty hides the line.
  final String? subtitle;

  /// Coral subtitle (at-risk only).
  final bool subtitleUrgent;

  /// Red dot on the bell. No unread source exists yet, so callers pass false.
  final bool hasUnread;

  /// Opens Notifications.
  final VoidCallback onBell;

  /// Sits at the right end of the eyebrow line, left of the bell (the sync
  /// chip). May be empty.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final sub = subtitle;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The sync chip shares the eyebrow line, just left of the bell:
              // beside the bell in the same row it would squeeze the greeting
              // onto two lines.
              _eyebrowLine(context),
              SizedBox(height: a.of(AuroraHomeTabSizes.headerGap)),
              Text(greeting, style: AuroraType.h1),
              if (sub != null && sub.isNotEmpty) ...[
                SizedBox(height: a.of(AuroraHomeTabSizes.headerGap)),
                Text(
                  sub,
                  style: AuroraHomeTabType.subtitle.copyWith(
                    color: subtitleUrgent
                        ? AuroraColors.coralDeep
                        : AuroraColors.inkSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(width: a.of(AuroraSpacing.space5)),
        _Bell(hasUnread: hasUnread, onTap: onBell),
      ],
    );
  }
}

extension on HomeHeader {
  Widget _eyebrowLine(BuildContext context) {
    final line = Row(
      children: [
        Expanded(child: Text(eyebrow, style: AuroraHomeTabType.eyebrow)),
        ?trailing,
      ],
    );
    if (!AuroraMotion.of(context).animates()) return line;
    return AnimatedSize(
      duration: AuroraMotionSync.headerResize,
      alignment: Alignment.topLeft,
      child: line,
    );
  }
}

class _Bell extends StatelessWidget {
  const _Bell({required this.hasUnread, required this.onTap});

  final bool hasUnread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: hasUnread ? '${HomeCopy.bell}, new' : HomeCopy.bell,
      child: Container(
        constraints: BoxConstraints(
          minWidth: AuroraSizes.minTouch,
          minHeight: AuroraSizes.minTouch,
        ),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AuroraColors.inkBorder,
            width: AuroraBorders.regular,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              size: a.of(AuroraIconSizes.md),
              color: AuroraColors.ink,
            ),
            if (hasUnread)
              Positioned(
                top: a.of(AuroraHomeTabSizes.bellDotTop),
                right: a.of(AuroraHomeTabSizes.bellDotRight),
                child: Container(
                  width: a.of(AuroraHomeTabSizes.bellDot),
                  height: a.of(AuroraHomeTabSizes.bellDot),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AuroraColors.coral,
                    border: Border.all(
                      color: AuroraColors.paper,
                      width: AuroraHomeTabSizes.bellDotBorder,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
