import 'package:flutter/cupertino.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_projects_budget.dart';
import '../../../../../core/theme/aurora_radius.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_sizes.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/theme/aurora_typography.dart';
import '../../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../budget_copy.dart';
import '../budget_dashed_box.dart';

/// The receipt block of the expense form: a dashed "Take a photo" button, or
/// the saved / chosen photo's row. [help] is the line under the button.
class BudgetReceiptPick extends StatelessWidget {
  const BudgetReceiptPick({
    super.key,
    required this.hasPhoto,
    required this.alreadySaved,
    required this.onTake,
    required this.onRemove,
    this.help,
    this.thumbKey,
  });

  /// A photo was taken in this form and will be saved with the expense.
  final bool hasPhoto;

  /// The expense (or its store trip) already has a receipt in Docs.
  final bool alreadySaved;
  final VoidCallback onTake;
  final VoidCallback onRemove;
  final String? help;

  /// Key on the photo's thumbnail, so C2 can start its flight there.
  final Key? thumbKey;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(BudgetCopy.receipt, style: AuroraType.label),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        if (hasPhoto || alreadySaved)
          _Chosen(
            thumbKey: thumbKey,
            saved: alreadySaved && !hasPhoto,
            onRemove: hasPhoto ? onRemove : null,
          )
        else
          AuroraPressable(
            onTap: onTake,
            semanticLabel: BudgetCopy.takeAPhoto,
            child: BudgetDashedBox(
              radius: AuroraRadius.md,
              padding: a.symmetric(
                horizontal: AuroraSpacing.space5,
                vertical: AuroraSpacing.space5,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: AuroraSizes.minTouch),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      CupertinoIcons.camera,
                      size: a.of(AuroraIconSizes.md),
                      color: AuroraColors.ink,
                    ),
                    SizedBox(width: a.of(AuroraSpacing.space3)),
                    Flexible(
                      child: Text(
                        BudgetCopy.takeAPhoto,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AuroraType.buttonSm,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (help != null && !hasPhoto && !alreadySaved) ...[
          SizedBox(height: a.of(AuroraSpacing.space3)),
          Text(help!, style: AuroraType.helper),
        ],
      ],
    );
  }
}

class _Chosen extends StatelessWidget {
  const _Chosen({
    required this.saved,
    required this.onRemove,
    this.thumbKey,
  });

  final Key? thumbKey;
  final bool saved;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      constraints: BoxConstraints(minHeight: AuroraSizes.minTouch),
      padding: a.all(AuroraSpacing.space5),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.md,
        border: Border.all(
          color: AuroraColors.inkInputBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Row(
        children: [
          Container(
            key: thumbKey,
            width: a.of(AuroraBudgetSizes.receiptThumb),
            height: a.of(AuroraBudgetSizes.receiptThumb),
            decoration: BoxDecoration(
              borderRadius: AuroraRadius.tile,
              border: Border.all(
                color: AuroraColors.inkTileBorder,
                width: AuroraBorders.regular,
              ),
            ),
            child: Icon(
              CupertinoIcons.doc_text,
              size: a.of(AuroraBudgetSizes.receiptIcon),
              color: AuroraColors.ink,
            ),
          ),
          SizedBox(width: a.of(AuroraSpacing.space5)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(BudgetCopy.receiptPhoto, style: AuroraType.rowTitle),
                SizedBox(height: a.of(AuroraSpacing.space1)),
                Text(
                  saved ? BudgetCopy.savedToDocs : BudgetCopy.savesToDocs,
                  style: AuroraType.meta,
                ),
              ],
            ),
          ),
          if (onRemove != null)
            AuroraPressable(
              onTap: onRemove,
              semanticLabel: BudgetCopy.removeReceipt,
              enforceTouchTarget: true,
              child: Icon(
                CupertinoIcons.xmark,
                size: a.of(AuroraIconSizes.sm),
                color: AuroraColors.inkSubtle,
              ),
            ),
        ],
      ),
    );
  }
}
