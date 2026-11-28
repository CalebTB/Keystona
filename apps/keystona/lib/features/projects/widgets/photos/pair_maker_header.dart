import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../photos_copy.dart';

/// `Cancel | New pair. | Next` (Save pair on the last step). The action is
/// greyed out until the step has what it needs. On the last step it is a
/// [SaveButton] and plays the save sequence ([status]).
class PairMakerHeader extends StatelessWidget {
  const PairMakerHeader({
    super.key,
    required this.actionLabel,
    required this.canGo,
    required this.onCancel,
    required this.onGo,
    this.isSave = false,
    this.status = SaveStatus.idle,
  });

  final String actionLabel;
  final bool canGo;
  final VoidCallback onCancel;
  final VoidCallback onGo;

  /// The last step: the action saves.
  final bool isSave;
  final SaveStatus status;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: a.symmetric(
        horizontal: AuroraSpacing.screenPadH,
        vertical: AuroraSpacing.space4,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AuroraColors.inkBorder,
            width: AuroraBorders.hairline,
          ),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: AuroraPressable(
                  onTap: onCancel,
                  semanticLabel: PhotosCopy.cancel,
                  enforceTouchTarget: true,
                  child: Text(PhotosCopy.cancel, style: AuroraType.cancel),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: box.maxWidth * AuroraSizes.sheetTitleFraction,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: a.of(AuroraSpacing.space3),
                ),
                child: Text(
                  PhotosCopy.newPair,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AuroraType.sheetTitle,
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: isSave
                    ? SaveButton(
                        label: actionLabel,
                        onPressed: canGo ? onGo : null,
                        status: status,
                        compact: true,
                      )
                    : AuroraPressable(
                        onTap: canGo ? onGo : null,
                        semanticLabel: actionLabel,
                        enforceTouchTarget: true,
                        child: Container(
                          constraints: BoxConstraints(
                            minHeight: a.of(AuroraSizes.buttonHeightSm),
                          ),
                          padding: a.symmetric(
                            horizontal: AuroraSpacing.pillHCompact,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: canGo
                                ? AuroraColors.cobalt
                                : AuroraColors.inkDisabledFill,
                            borderRadius: AuroraRadius.full,
                          ),
                          child: Text(
                            actionLabel,
                            maxLines: 1,
                            style: AuroraType.buttonSm.copyWith(
                              color: canGo
                                  ? AuroraColors.paper
                                  : AuroraColors.inkPlaceholder,
                            ),
                          ),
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
