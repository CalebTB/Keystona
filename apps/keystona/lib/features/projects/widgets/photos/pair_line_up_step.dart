import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_chip.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../../core/widgets/aurora/aurora_text_field.dart';
import '../../../../core/widgets/aurora/aurora_toggle_row.dart';
import '../../models/project_photo.dart';
import '../../photos_copy.dart';
import '../../services/pair_draft.dart';
import 'pair_slider.dart';
import 'photo_segmented_control.dart';
import 'photo_tag_pill.dart';

/// Step 3: slide or fade the before over the after, name the pair, maybe make
/// it the project cover. A look only: nothing about the overlay is saved.
class PairLineUpStep extends StatelessWidget {
  const PairLineUpStep({
    super.key,
    required this.before,
    required this.after,
    required this.beforeDay,
    required this.afterDay,
    required this.gapText,
    required this.phaseText,
    required this.mode,
    required this.position,
    required this.fade,
    required this.nameController,
    required this.cover,
    required this.onMode,
    required this.onPosition,
    required this.onFade,
    required this.onName,
    required this.onCover,
    required this.onChangePhotos,
  });

  final ProjectPhoto before;
  final ProjectPhoto after;
  final int beforeDay;
  final int afterDay;
  final String gapText;
  final String phaseText;
  final PairPreviewMode mode;
  final double position;
  final double fade;
  final TextEditingController nameController;
  final bool cover;
  final ValueChanged<PairPreviewMode> onMode;
  final ValueChanged<double> onPosition;
  final ValueChanged<double> onFade;
  final ValueChanged<String> onName;
  final ValueChanged<bool> onCover;
  final VoidCallback onChangePhotos;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final name = nameController.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: AuroraPhotosSizes.previewAspect,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: AuroraRadius.xl,
              border: Border.all(color: AuroraColors.cobaltBorder, width: AuroraBorders.regular),
            ),
            child: ClipRRect(
              borderRadius: AuroraRadius.xl,
              child: PairSlider(
                before: before,
                after: after,
                mode: mode,
                position: position,
                fade: fade,
                onPosition: onPosition,
                beforeLabel: PhotosCopy.beforeDay(beforeDay),
                afterLabel: PhotosCopy.afterDay(afterDay),
                pillSize: PhotoPillSize.card,
                knobSize: AuroraPhotosSizes.knobSmall,
                semanticLabel: PhotosCopy.stepLineUp,
              ),
            ),
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space5)),
        PhotoSegmentedControl(
          labels: const [PhotosCopy.slide, PhotosCopy.fade],
          selected: mode.index,
          onChanged: (i) => onMode(PairPreviewMode.values[i]),
        ),
        if (mode == PairPreviewMode.fade) ...[
          SizedBox(height: a.of(AuroraSpacing.space4)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(PhotosCopy.stepBefore, style: AuroraType.label),
              Text(PhotosCopy.stepAfter, style: AuroraType.label),
            ],
          ),
          Slider(
            value: fade,
            max: AuroraPhotosSizes.fadeMax,
            activeColor: AuroraColors.cobalt,
            semanticFormatterCallback: (_) => PhotosCopy.fadeLabel,
            onChanged: onFade,
          ),
        ],
        SizedBox(height: a.of(AuroraSpacing.space7)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                gapText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuroraPhotosType.gap,
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space3)),
            Flexible(
              child: Text(
                phaseText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: AuroraType.meta,
              ),
            ),
          ],
        ),
        SizedBox(height: a.of(AuroraSpacing.space7)),
        AuroraTextField(
          label: PhotosCopy.nameLabel,
          controller: nameController,
          required: true,
          hintText: PhotosCopy.nameHint,
          helperText: PhotosCopy.nameHelper,
          maxLength: AuroraPhotosSizes.nameMax,
          onChanged: onName,
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Wrap(
          spacing: a.of(AuroraSpacing.space2),
          runSpacing: a.of(AuroraSpacing.space2),
          children: [
            for (final s in PhotosCopy.nameSuggestions.where((s) => s != name))
              FilterPill(
                label: s,
                selected: false,
                onTap: () {
                  nameController.text = s;
                  onName(s);
                },
              ),
          ],
        ),
        SizedBox(height: a.of(AuroraSpacing.space7)),
        AuroraToggleRow(
          label: PhotosCopy.coverToggle,
          helperText: PhotosCopy.coverToggleHint,
          value: cover,
          onChanged: onCover,
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        AuroraPressable(
          onTap: onChangePhotos,
          semanticLabel: PhotosCopy.changePhotos,
          child: Container(
            constraints: BoxConstraints(minHeight: a.minControl(AuroraSizes.minTouch)),
            alignment: Alignment.center,
            child: Text(
              PhotosCopy.changePhotos,
              style: AuroraType.buttonSm.copyWith(color: AuroraColors.cobalt),
            ),
          ),
        ),
      ],
    );
  }
}
