import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_button.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../contacts_copy.dart';

/// Grabber (sheets only), then Cancel, the title and a Save pill that stays
/// grey until the form is valid.
class ContactFormHeader extends StatelessWidget {
  const ContactFormHeader({
    super.key,
    required this.title,
    required this.onCancel,
    required this.onSave,
    required this.showGrabber,
    this.status = SaveStatus.idle,
  });

  final String title;
  final VoidCallback onCancel;

  /// Null keeps Save disabled.
  final VoidCallback? onSave;
  final bool showGrabber;
  final SaveStatus status;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showGrabber)
          Container(
            margin: EdgeInsets.only(top: a.of(AuroraSpacing.space3)),
            width: AuroraSizes.grabberWidth,
            height: AuroraSizes.grabberHeight,
            decoration: const BoxDecoration(
              color: AuroraColors.inkBorderStrong,
              borderRadius: AuroraRadius.bar,
            ),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            a.of(AuroraSpacing.screenPadH),
            a.of(AuroraSpacing.space2),
            a.of(AuroraSpacing.screenPadH),
            a.of(AuroraSpacing.space4),
          ),
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AuroraPressable(
                      onTap: onCancel,
                      semanticLabel: ContactsCopy.cancel,
                      enforceTouchTarget: true,
                      child: Text(
                        ContactsCopy.cancel,
                        style: AuroraType.cancel,
                      ),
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
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AuroraType.sheetTitle,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: SaveButton(
                      label: ContactsCopy.save,
                      compact: true,
                      status: status,
                      onPressed: onSave,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(
          height: AuroraBorders.hairline,
          thickness: AuroraBorders.hairline,
          color: AuroraColors.inkBorder,
        ),
      ],
    );
  }
}
