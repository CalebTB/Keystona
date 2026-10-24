import 'package:flutter/material.dart';

import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_button.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../core/widgets/aurora/aurora_text_field.dart';
import '../projects_copy.dart';

/// A sheet with one text field for the "Next time" note. Resolves to the
/// text, or null when cancelled.
class ProjectNextTimeSheet extends StatefulWidget {
  const ProjectNextTimeSheet({super.key, this.initial});

  final String? initial;

  static Future<String?> show(BuildContext context, {String? initial}) =>
      AuroraSheet.showAuto<String>(
        context,
        title: ProjectsCopy.nextTimeTitle,
        child: ProjectNextTimeSheet(initial: initial),
      );

  @override
  State<ProjectNextTimeSheet> createState() => _ProjectNextTimeSheetState();
}

class _ProjectNextTimeSheetState extends State<ProjectNextTimeSheet> {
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
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuroraTextField(
            label: ProjectsCopy.nextTimeEyebrow,
            controller: _controller,
            hintText: ProjectsCopy.nextTimeHint,
            maxLines: AuroraProjectSizes.notesMinLines,
            maxLength: AuroraProjectSizes.notesMaxLength,
          ),
          SizedBox(height: a.of(AuroraSpacing.space7)),
          PrimaryButton(
            label: ProjectsCopy.nextTimeSave,
            expand: true,
            onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          ),
        ],
      ),
    );
  }
}
