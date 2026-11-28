import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../../core/widgets/aurora/aurora_text_field.dart';
import '../../../../core/widgets/snackbar_service.dart';
import '../../photos_copy.dart';

/// Edit-caption sheet. Resolves to the new caption (possibly empty to clear
/// it), or null when cancelled.
///
/// With [save] the sheet runs the write itself through the save sequence
/// (arch, "Saved", hold) and closes only after it; a failed write shows
/// [PhotosCopy.saveFailed] and keeps the sheet open. With [allowEmpty] false
/// an empty text just closes (null). Without [save] it closes at once.
Future<String?> showPhotoCaptionSheet(
  BuildContext context, {
  String? initial,
  String title = PhotosCopy.captionTitle,
  String label = PhotosCopy.captionLabel,
  Future<void> Function(String text)? save,
  bool allowEmpty = true,
}) {
  return AuroraSheet.show<String>(
    context,
    title: title,
    child: _CaptionBody(
      initial: initial,
      label: label,
      save: save,
      allowEmpty: allowEmpty,
    ),
  );
}

class _CaptionBody extends StatefulWidget {
  const _CaptionBody({
    this.initial,
    required this.label,
    this.save,
    required this.allowEmpty,
  });

  final String? initial;
  final String label;
  final Future<void> Function(String text)? save;
  final bool allowEmpty;

  @override
  State<_CaptionBody> createState() => _CaptionBodyState();
}

class _CaptionBodyState extends State<_CaptionBody> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );
  SaveStatus _status = SaveStatus.idle;

  Future<void> _submit() async {
    if (_status != SaveStatus.idle && _status != SaveStatus.failed) return;
    final text = _controller.text;
    final write = widget.save;
    final navigator = Navigator.of(context);
    if (write == null || (!widget.allowEmpty && text.trim().isEmpty)) {
      navigator.pop(widget.allowEmpty || text.trim().isNotEmpty ? text : null);
      return;
    }
    try {
      await runSave(
        context,
        onStatus: (s) {
          if (mounted) setState(() => _status = s);
        },
        save: () async {
          await write(text);
          return SaveOutcome.saved;
        },
        onDone: () => navigator.pop(text),
      );
    } catch (_) {
      if (mounted) SnackbarService.showError(context, PhotosCopy.saveFailed);
    }
  }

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
            onPressed: _submit,
            status: _status,
          ),
        ],
      ),
    );
  }
}
