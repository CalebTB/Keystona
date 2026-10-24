import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../../core/widgets/aurora/aurora_text_field.dart';
import '../../photos_copy.dart';

/// Edit-caption sheet. Resolves to the new caption (possibly empty to clear
/// it), or null when cancelled.
Future<String?> showPhotoCaptionSheet(
  BuildContext context, {
  String? initial,
  String title = PhotosCopy.captionTitle,
  String label = PhotosCopy.captionLabel,
}) {
  return AuroraSheet.show<String>(
    context,
    title: title,
    child: _CaptionBody(initial: initial, label: label),
  );
}

class _CaptionBody extends StatefulWidget {
  const _CaptionBody({this.initial, required this.label});

  final String? initial;
  final String label;

  @override
  State<_CaptionBody> createState() => _CaptionBodyState();
}

class _CaptionBodyState extends State<_CaptionBody> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuroraTextField(
            label: widget.label,
            controller: _controller,
            maxLength: AuroraPhotosSizes.captionMax,
          ),
          SizedBox(height: a.of(AuroraSpacing.space7)),
          SaveButton(
            label: PhotosCopy.captionSave,
            expand: true,
            onPressed: () => Navigator.of(context).pop(_controller.text),
          ),
        ],
      ),
    );
  }
}
