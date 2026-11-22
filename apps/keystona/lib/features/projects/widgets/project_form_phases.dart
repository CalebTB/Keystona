import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_motion.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../presenters/project_form_values.dart';
import '../projects_copy.dart';
import 'project_section_label.dart';

/// "START WITH THESE PHASES": a numbered, read-only list with a guessed
/// amount per phase. Phases are edited on the project afterwards.
class ProjectFormPhases extends StatefulWidget {
  const ProjectFormPhases({super.key, required this.rows, required this.help});

  final List<FormPhaseRow> rows;
  final String help;

  @override
  State<ProjectFormPhases> createState() => _ProjectFormPhasesState();
}

/// D6: the phases drop in one after another, 140 ms apart, on one
/// controller; it replays when the template (the names) changes, not when
/// only an amount does. Reduce Motion: a plain crossfade, no stagger.
class _ProjectFormPhasesState extends State<ProjectFormPhases>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drop = AnimationController(vsync: this);
  bool _started = false;

  List<FormPhaseRow> get rows => widget.rows;
  String get help => widget.help;

  List<String> _names(List<FormPhaseRow> r) => [for (final x in r) x.name];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _play();
    }
  }

  @override
  void didUpdateWidget(ProjectFormPhases old) {
    super.didUpdateWidget(old);
    if (!listEquals(_names(old.rows), _names(rows))) _play();
  }

  void _play() {
    final motion = AuroraMotion.of(context);
    final steps = rows.isEmpty ? 0 : rows.length - 1;
    _drop.duration = motion.animates()
        ? AuroraMotionProjects.phaseStagger * steps + AuroraMotion.row
        : AuroraMotion.fade;
    _drop.forward(from: 0);
  }

  @override
  void dispose() {
    _drop.dispose();
    super.dispose();
  }

  Widget _dropped(int i, Widget child) {
    final motion = AuroraMotion.of(context);
    final total = _drop.duration!.inMilliseconds;
    final start = motion.animates()
        ? AuroraMotionProjects.phaseStagger.inMilliseconds * i / total
        : 0.0;
    final end = motion.animates()
        ? start + AuroraMotion.row.inMilliseconds / total
        : 1.0;
    final t = CurvedAnimation(
      parent: _drop,
      curve: Interval(start, end.clamp(0.0, 1.0), curve: AuroraMotion.out),
    );
    return AnimatedBuilder(
      animation: t,
      builder: (_, c) => Opacity(
        opacity: t.value,
        child: Transform.translate(
          offset: Offset(
            0,
            motion.animates() ? -AuroraMotion.tabRise * (1 - t.value) : 0,
          ),
          child: c,
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ProjectSectionLabel(
          ProjectsCopy.phasesEyebrow,
          trailing: Text(
            ProjectsCopy.phasesNote,
            textAlign: TextAlign.right,
            style: AuroraProjectType.metaNote,
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        for (var i = 0; i < rows.length; i++) ...[
          _dropped(i, _Row(row: rows[i])),
          SizedBox(height: a.of(AuroraSpacing.space2)),
        ],
        Text(help, style: AuroraType.helper),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.row});

  final FormPhaseRow row;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final circle = a.of(AuroraProjectSizes.phaseNumber);
    return Container(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space5,
        vertical: AuroraSpacing.space4,
      ),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.md,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: circle,
            height: circle,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AuroraColors.inkCheckBorder,
                width: AuroraBorders.emphasis,
              ),
            ),
            child: Text('${row.number}', style: AuroraProjectType.phaseNumber),
          ),
          SizedBox(width: a.of(AuroraSpacing.space4)),
          Expanded(child: Text(row.name, style: AuroraProjectType.listTitle)),
          if (row.amount.isNotEmpty) ...[
            SizedBox(width: a.of(AuroraSpacing.space3)),
            Text(row.amount, style: AuroraType.meta),
          ],
        ],
      ),
    );
  }
}
