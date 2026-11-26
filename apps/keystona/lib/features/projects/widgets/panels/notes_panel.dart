import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/aurora/aurora_reveal.dart';
import '../../models/project.dart';
import '../../notes_copy.dart';
import '../../presenters/note_presenter.dart';
import '../../project_people_routes.dart';
import '../../providers/project_journal_provider.dart';
import '../projdoc_more_row.dart';
import '../projdoc_more_skeleton.dart';

/// Notes row of ProjectDetail's More list: the count and the pinned (else
/// newest) note. Opens the project's notes.
class NotesPanel extends ConsumerWidget {
  const NotesPanel({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(projectJournalProvider(project.id));
    final notes = async.value;
    final loading = notes == null && !async.hasError;
    final summary = notes == null
        ? NotesCopy.panelError
        : (NotePresenter.panelSummary(notes) ?? NotesCopy.panelEmpty);
    final row = ProjdocMoreRow(
      icon: Icons.sticky_note_2_outlined,
      title: NotesCopy.title,
      summary: summary,
      onTap: () => context.push(ProjectPeopleRoutes.notes(project.id)),
    );
    return AuroraSkeletonSwitcher(
      loading: loading,
      skeleton: const ProjdocMoreSkeleton(),
      child: row,
    );
  }
}
