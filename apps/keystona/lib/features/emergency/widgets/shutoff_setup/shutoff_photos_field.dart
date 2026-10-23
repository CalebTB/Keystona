import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_field_chrome.dart';
import '../../presenters/shutoff_photo_draft.dart';
import 'shutoff_photo_slot.dart';

/// "PHOTOS" and a row of slots, with an optional helper line. [labels] has
/// one caption per draft.
class ShutoffPhotosField extends StatelessWidget {
  const ShutoffPhotosField({
    super.key,
    required this.title,
    required this.drafts,
    required this.labels,
    required this.onSlotTap,
    this.helper,
  });

  final String title;
  final List<ShutoffPhotoDraft> drafts;
  final List<String> labels;
  final void Function(int index) onSlotTap;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuroraFieldLabel(label: title, isRequired: false),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Row(
          children: [
            for (var i = 0; i < drafts.length; i++) ...[
              if (i > 0) SizedBox(width: a.of(AuroraSpacing.space4)),
              Expanded(
                child: ShutoffPhotoSlot(
                  draft: drafts[i],
                  label: labels[i],
                  onTap: () => onSlotTap(i),
                ),
              ),
            ],
          ],
        ),
        if (helper != null) ...[
          SizedBox(height: a.of(AuroraSpacing.space3)),
          AuroraFieldHelper(text: helper!),
        ],
      ],
    );
  }
}
