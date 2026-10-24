import 'package:flutter/material.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_text_field.dart';
import '../presenters/project_money.dart';
import '../projects_copy.dart';

/// START and TARGET FINISH side by side (stacked at large text), each a
/// read-only field that opens the date picker.
class ProjectFormDates extends StatefulWidget {
  const ProjectFormDates({
    super.key,
    required this.start,
    required this.end,
    required this.onPickStart,
    required this.onPickEnd,
    this.durationLabel,
    this.errorLabel,
  });

  final DateTime? start;
  final DateTime? end;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;

  /// "6 WEEKS" under the finish field.
  final String? durationLabel;

  /// Replaces the duration when the dates do not work.
  final String? errorLabel;

  @override
  State<ProjectFormDates> createState() => _ProjectFormDatesState();
}

class _ProjectFormDatesState extends State<ProjectFormDates> {
  final _start = TextEditingController();
  final _end = TextEditingController();

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(ProjectFormDates old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    _start.text = _text(widget.start);
    _end.text = _text(widget.end);
  }

  static String _text(DateTime? d) => d == null ? '' : ProjectMoney.fullDate(d);

  @override
  void dispose() {
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final startField = AuroraTextField(
      label: ProjectsCopy.startLabel,
      controller: _start,
      hintText: ProjectsCopy.datePlaceholder,
      readOnly: true,
      onTap: widget.onPickStart,
    );
    final endField = AuroraTextField(
      label: ProjectsCopy.finishLabel,
      controller: _end,
      hintText: ProjectsCopy.datePlaceholder,
      readOnly: true,
      onTap: widget.onPickEnd,
      helperText: widget.errorLabel ?? widget.durationLabel,
    );
    if (a.textScale > _stackAt) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          startField,
          SizedBox(height: a.of(AuroraSpacing.space5)),
          endField,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: startField),
        SizedBox(width: a.of(AuroraSpacing.space3)),
        Expanded(child: endField),
      ],
    );
  }

  /// Above this text scale the two date fields stack.
  static const double _stackAt = 1.3;
}
