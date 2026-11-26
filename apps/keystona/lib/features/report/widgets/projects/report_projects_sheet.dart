import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../../core/widgets/error_view.dart';
import '../../models/report_project_choices.dart';
import '../../providers/report_builder_data.dart';
import '../../report_builder_copy.dart';
import '../builder/report_builder_skeleton.dart';
import 'project_check_card.dart';
import 'still_going_card.dart';

/// "Projects in the report" (kit ReportProjects): finished projects as
/// checkbox cards, and the projects still going behind one switch. Cancelled
/// projects never appear. The choice reaches the draft only on Done.
class ReportProjectsSheet extends ConsumerStatefulWidget {
  const ReportProjectsSheet({
    super.key,
    required this.propertyId,
    required this.selection,
  });

  final String propertyId;

  /// Working choice; the opener reads it on Done.
  final ValueNotifier<ReportProjectSelection> selection;

  /// Opens the sheet; [onDone] gets the chosen ids and the in-progress switch.
  /// Done closes with the sheet's own navigator (the opener's context sits on
  /// the same one).
  static Future<void> show(
    BuildContext context, {
    required String propertyId,
    required List<String> initialIds,
    required bool includeInProgress,
    required void Function(List<String> ids, bool includeInProgress) onDone,
  }) {
    final selection = ValueNotifier(
      ReportProjectSelection(
        ids: initialIds.toSet(),
        inProgress: includeInProgress,
      ),
    );
    return AuroraSheet.show<void>(
      context,
      title: ReportBuilderCopy.sheetTitle,
      confirmLabel: ReportBuilderCopy.sheetDone,
      height: AuroraSheetHeight.extra,
      onConfirm: () {
        onDone(selection.value.ids.toList(), selection.value.inProgress);
        // The sheet sits on the root navigator, above the tab shell.
        Navigator.of(context, rootNavigator: true).pop();
      },
      child: ReportProjectsSheet(propertyId: propertyId, selection: selection),
    ).whenComplete(selection.dispose);
  }

  @override
  ConsumerState<ReportProjectsSheet> createState() =>
      _ReportProjectsSheetState();
}

class _ReportProjectsSheetState extends ConsumerState<ReportProjectsSheet> {
  @override
  Widget build(BuildContext context) {
    final choices = ref.watch(reportProjectChoicesProvider(widget.propertyId));
    final data = choices.value;
    if (data == null && choices.hasError) {
      return ErrorView(
        message: ReportBuilderCopy.projectsError,
        onRetry: () =>
            ref.invalidate(reportProjectChoicesProvider(widget.propertyId)),
      );
    }
    return AuroraSkeletonSwitcher(
      loading: data == null,
      skeleton: const ReportBuilderSkeleton(),
      child: data == null
          ? const SizedBox.shrink()
          : AuroraRevealItem(
              index: 0,
              child: ValueListenableBuilder<ReportProjectSelection>(
                valueListenable: widget.selection,
                builder: (context, selection, _) => _Body(
                  choices: data,
                  selection: selection,
                  onToggle: (id) =>
                      widget.selection.value = selection.toggled(id),
                  onInProgress: (v) =>
                      widget.selection.value = selection.withInProgress(v),
                ),
              ),
            ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.choices,
    required this.selection,
    required this.onToggle,
    required this.onInProgress,
  });

  final ReportProjectChoices choices;
  final ReportProjectSelection selection;
  final ValueChanged<String> onToggle;
  final ValueChanged<bool> onInProgress;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: a.of(AuroraSpacing.space3),
      children: [
        Text(ReportBuilderCopy.sheetLead, style: AuroraType.bodyLg),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        if (choices.finished.isEmpty)
          Text(ReportBuilderCopy.sheetEmpty, style: AuroraType.bodyLg),
        for (final p in choices.finished)
          ProjectCheckCard(
            key: ValueKey(p.id),
            project: p,
            checked: selection.ids.contains(p.id),
            onChanged: (_) => onToggle(p.id),
          ),
        if (choices.stillGoing.isNotEmpty) ...[
          SizedBox(height: a.of(AuroraSpacing.space3)),
          Text(ReportBuilderCopy.stillGoing, style: AuroraType.label),
          StillGoingCard(
            projects: choices.stillGoing,
            on: selection.inProgress,
            onChanged: onInProgress,
          ),
          Text(ReportBuilderCopy.stillGoingHelp, style: AuroraType.helper),
        ],
      ],
    );
  }
}
