import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_chip.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';
import '../photos_copy.dart';

/// Where a new photo comes from.
enum PhotoSource { camera, library }

/// What the user chose in the add-photo sheet.
class PhotoAddChoice {
  const PhotoAddChoice({required this.source, required this.photoType});

  final PhotoSource source;

  /// `before`, `after` or `progress`.
  final String photoType;
}

/// "Add a photo": Before / After / Progress, then camera or library.
/// Resolves to null when dismissed.
Future<PhotoAddChoice?> showPhotoUploadTypeSheet(BuildContext context) {
  return AuroraSheet.showAuto<PhotoAddChoice>(
    context,
    title: PhotosCopy.addTitle,
    child: const _AddPhotoBody(),
  );
}

class _AddPhotoBody extends StatefulWidget {
  const _AddPhotoBody();

  @override
  State<_AddPhotoBody> createState() => _AddPhotoBodyState();
}

class _AddPhotoBodyState extends State<_AddPhotoBody> {
  static const _types = [
    ('before', PhotosCopy.typeBefore),
    ('after', PhotosCopy.typeAfter),
    ('progress', PhotosCopy.typeProgress),
  ];

  String _type = 'progress';

  void _choose(PhotoSource source) => Navigator.of(context)
      .pop(PhotoAddChoice(source: source, photoType: _type));

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(PhotosCopy.addTypeLabel, style: AuroraType.label),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Wrap(
          spacing: a.of(AuroraSpacing.space3),
          runSpacing: a.of(AuroraSpacing.space3),
          children: [
            for (final t in _types)
              FilterPill(
                label: t.$2,
                selected: _type == t.$1,
                onTap: () => setState(() => _type = t.$1),
              ),
          ],
        ),
        SizedBox(height: a.of(AuroraSpacing.space7)),
        _SourceRow(
          icon: Icons.photo_camera_outlined,
          label: PhotosCopy.addCamera,
          onTap: () => _choose(PhotoSource.camera),
        ),
        const Divider(
          height: AuroraBorders.hairline,
          thickness: AuroraBorders.hairline,
          color: AuroraColors.inkBorder,
        ),
        _SourceRow(
          icon: Icons.photo_library_outlined,
          label: PhotosCopy.addLibrary,
          onTap: () => _choose(PhotoSource.library),
        ),
      ],
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        constraints: BoxConstraints(minHeight: a.minControl(AuroraSizes.actionRow)),
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            Icon(icon, size: a.of(AuroraIconSizes.xl), color: AuroraColors.ink),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            Expanded(child: Text(label, style: AuroraType.rowTitle)),
          ],
        ),
      ),
    );
  }
}
