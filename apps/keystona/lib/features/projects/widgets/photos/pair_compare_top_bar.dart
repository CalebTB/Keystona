import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../photos_copy.dart';

/// Dark bar of PhotoCompare: back to Photos, the pair's name, and "more".
class PairCompareTopBar extends StatelessWidget {
  const PairCompareTopBar({
    super.key,
    required this.name,
    required this.onBack,
    required this.onMore,
  });

  final String name;
  final VoidCallback onBack;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final side = a.minControl(AuroraSizes.minTouch);
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: AuroraPressable(
              onTap: onBack,
              semanticLabel: PhotosCopy.compareBack,
              enforceTouchTarget: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.chevron_back,
                    size: a.of(AuroraIconSizes.lg),
                    color: AuroraPhotosColors.onViewer,
                  ),
                  SizedBox(width: a.of(AuroraSpacing.space1)),
                  Flexible(
                    child: Text(
                      PhotosCopy.compareBack,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraType.button.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AuroraPhotosColors.onViewer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Flexible(
          flex: 2,
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AuroraType.sheetTitle.copyWith(color: AuroraPhotosColors.onViewer),
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: AuroraPressable(
              onTap: onMore,
              semanticLabel: PhotosCopy.pairActions,
              child: SizedBox(
                width: side,
                height: side,
                child: Icon(
                  CupertinoIcons.ellipsis,
                  size: a.of(AuroraIconSizes.md),
                  color: AuroraPhotosColors.onViewer,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
