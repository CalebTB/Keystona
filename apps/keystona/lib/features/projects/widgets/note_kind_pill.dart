import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/widgets/aurora/aurora_chip.dart';
import '../models/project_journal_note.dart';

/// The word that marks a note's kind: NOTE (quiet outline), DECIDED (olive)
/// or FOLLOW UP (amber). Words always carry the meaning.
class NoteKindPill extends StatelessWidget {
  const NoteKindPill({super.key, required this.kind});

  final String kind;

  @override
  Widget build(BuildContext context) {
    final (Color text, Color border) = switch (kind) {
      ProjectNoteKinds.decided => (AuroraColors.limeDeep, AuroraColors.limeDeep),
      ProjectNoteKinds.followUp => (AuroraColors.amberDeep, AuroraColors.amber),
      _ => (AuroraColors.inkSecondary, AuroraColors.inkBorderStrong),
    };
    return StatusChip(
      label: ProjectNoteKinds.labelFor(kind),
      background: AuroraColors.paper,
      foreground: text,
      borderColor: border,
    );
  }
}
