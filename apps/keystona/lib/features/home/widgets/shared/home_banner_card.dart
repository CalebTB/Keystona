import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../home_copy.dart';
import '../../models/home_snapshot.dart';

/// An urgent banner (insurance, emergency info, freeze): a white card with a
/// coral (urgent) or amber (warning) left rule and an x that hides it for the
/// session. Words always carry the meaning; the rule only adds color.
class HomeBannerCard extends StatelessWidget {
  const HomeBannerCard({
    super.key,
    required this.banner,
    required this.onTap,
    required this.onHide,
  });

  final HomeBanner banner;
  final VoidCallback onTap;
  final VoidCallback onHide;

  Color get _rule => banner.tone == HomeBannerTone.urgent
      ? AuroraColors.coral
      : AuroraColors.amberDot;

  Color get _eyebrow => banner.tone == HomeBannerTone.urgent
      ? AuroraColors.coralDeep
      : AuroraColors.amberDeep;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final rule = AuroraBorders.accentRule;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.banner,
        border: Border.all(color: AuroraColors.inkBorder),
      ),
      child: ClipRRect(
        borderRadius: AuroraRadius.banner,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: rule,
              child: ColoredBox(color: _rule),
            ),
            Padding(
              padding: EdgeInsets.only(left: rule),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AuroraPressable(
                      onTap: onTap,
                      semanticLabel:
                          '${banner.eyebrow}. ${banner.title}. ${banner.detail}',
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: a.of(AuroraSpacing.space7),
                          top: a.of(AuroraSpacing.space6),
                          bottom: a.of(AuroraSpacing.space6),
                        ),
                        child: ExcludeSemantics(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: a.of(AuroraHomeTabSizes.bannerDot),
                                    height: a.of(AuroraHomeTabSizes.bannerDot),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _rule,
                                    ),
                                  ),
                                  SizedBox(width: a.of(AuroraSpacing.space2)),
                                  Flexible(
                                    child: Text(
                                      banner.eyebrow,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AuroraType.sectionTitle.copyWith(
                                        color: _eyebrow,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: a.of(AuroraHomeTabSizes.bannerTextGap),
                              ),
                              Text(
                                banner.title,
                                style: AuroraHomeTabType.insightTitle,
                              ),
                              SizedBox(
                                height: a.of(AuroraHomeTabSizes.bannerTextGap),
                              ),
                              Text(
                                banner.detail,
                                style: AuroraHomeTabType.detail,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  AuroraPressable(
                    onTap: onHide,
                    semanticLabel: HomeCopy.hideBanner,
                    child: SizedBox(
                      width: a.minControl(AuroraSizes.minTouch),
                      height: a.minControl(AuroraSizes.minTouch),
                      child: Icon(
                        Icons.close_rounded,
                        size: a.of(AuroraHomeTabSizes.bannerHideGlyph),
                        color: AuroraColors.inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
