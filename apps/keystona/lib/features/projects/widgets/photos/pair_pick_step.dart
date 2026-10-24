import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../models/project_photo.dart';
import '../../photos_copy.dart';
import '../../services/pair_draft.dart';
import '../../services/photo_format.dart';
import '../../services/photo_grouping_service.dart';
import 'pair_picker_section.dart';
import 'pair_slot.dart';
import 'pair_take_after_card.dart';
import 'photo_tag_pill.dart';

/// Steps 1 and 2: the two slots, the prompt, "Take the after now" and the
/// project's photos by phase to pick from.
class PairPickStep extends StatelessWidget {
  const PairPickStep({
    super.key,
    required this.draft,
    required this.sections,
    required this.beforeDay,
    required this.afterDay,
    required this.onPick,
    required this.onEditBefore,
    required this.onEditAfter,
    required this.onTakeAfter,
  });

  final PairDraft draft;
  final List<PhotoSection> sections;
  final int? beforeDay;
  final int? afterDay;
  final ValueChanged<ProjectPhoto> onPick;
  final VoidCallback onEditBefore;
  final VoidCallback onEditAfter;
  final VoidCallback onTakeAfter;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final afterStep = draft.step == PairStep.after;
    final before = draft.before;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: PairSlot(
                tag: PhotoTag.before,
                photo: before,
                dayNumber: beforeDay,
                active: !afterStep,
                emptyText: PhotosCopy.pickBelow,
                onTap: onEditBefore,
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space4)),
            Expanded(
              child: PairSlot(
                tag: PhotoTag.after,
                photo: draft.after,
                dayNumber: afterDay,
                active: afterStep,
                emptyText: afterStep ? PhotosCopy.pickBelow : PhotosCopy.slotNext,
                onTap: before == null ? null : onEditAfter,
              ),
            ),
          ],
        ),
        SizedBox(height: a.of(AuroraSpacing.space5)),
        Text(
          afterStep
              ? PhotosCopy.afterPrompt(
                  before == null ? null : PhotoFormat.dateWords(before.date),
                )
              : PhotosCopy.pickBeforePrompt,
          style: AuroraType.bodyLg,
        ),
        if (afterStep) ...[
          SizedBox(height: a.of(AuroraSpacing.space8)),
          PairTakeAfterCard(onTap: onTakeAfter),
        ],
        for (final s in sections.where((s) => !s.isEmpty)) ...[
          SizedBox(height: a.of(AuroraSpacing.space8)),
          PairPickerSection(
            key: ValueKey(s.id),
            section: s,
            before: before,
            after: draft.after,
            pickingAfter: afterStep,
            onPick: onPick,
          ),
        ],
      ],
    );
  }
}
