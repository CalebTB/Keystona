import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_button.dart';
import '../projects_copy.dart';

/// A bottom date picker (wheel) with Cancel and Done. Resolves to the picked
/// day, or null when cancelled.
class ProjectDatePicker extends StatefulWidget {
  const ProjectDatePicker({super.key, required this.initial});

  final DateTime initial;

  /// Earliest and latest day a project date may be.
  static final DateTime first = DateTime(2000);
  static final DateTime last = DateTime(2060);

  static Future<DateTime?> show(BuildContext context, {DateTime? initial}) {
    final now = DateTime.now();
    return showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (_) => ProjectDatePicker(initial: initial ?? now),
    );
  }

  @override
  State<ProjectDatePicker> createState() => _ProjectDatePickerState();
}

class _ProjectDatePickerState extends State<ProjectDatePicker> {
  late DateTime _picked = widget.initial;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Material(
      color: AuroraColors.paper,
      child: SizedBox(
        height: a.of(AuroraProjectSizes.pickerHeight),
        child: Column(
          children: [
            Padding(
              padding: a.symmetric(horizontal: AuroraSpacing.space5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GhostButton(
                    label: ProjectsCopy.cancel,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  GhostButton(
                    label: 'Done',
                    onPressed: () => Navigator.of(context).pop(_picked),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoTheme(
                data: const CupertinoThemeData(
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: TextStyle(
                      color: AuroraColors.ink,
                    ),
                  ),
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: widget.initial,
                  minimumDate: ProjectDatePicker.first,
                  maximumDate: ProjectDatePicker.last,
                  onDateTimeChanged: (d) => _picked = d,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
