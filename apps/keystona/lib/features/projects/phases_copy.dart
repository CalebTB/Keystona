/// Copy of the Phases screens. Kit copy is exact; lines the kit does not draw
/// are marked "invented" and listed in the sprint report.
abstract final class PhasesCopy {
  // ── PhasesEditor ──────────────────────────────────────────────────────────
  static const title = 'Phases';
  static const reorder = 'Reorder';
  static const reorderDone = 'Done';
  static const reorderHint = 'Hold and drag to change the order';
  static const moveUp = 'Move up'; // invented (screen reader action)
  static const moveDown = 'Move down'; // invented (screen reader action)
  static const back = 'Back'; // invented (fallback while the name loads)

  static String moveLabel(String name, int position, int total) =>
      'Move $name, position $position of $total';

  static const skipNumber = 'SKIP';
  static const notScheduled = 'NOT SCHEDULED YET';
  static const noNotes = 'No notes yet.';

  // Status words (PhaseEdit and the row control).
  static const statuses = <(String, String)>[
    ('planning', 'Planned'),
    ('in_progress', 'Active'),
    ('completed', 'Done'),
    ('cancelled', 'Skip'),
  ];
  static const statusLabel = 'Status';

  // Row details.
  static const conflictSuffix = ' is still active. Mark it done?';
  static const markItDone = 'Mark it done';
  static const keepBoth = 'Keep both active';
  static const editDetails = 'Edit details';
  static const delete = 'Delete';

  // Overview.
  static String allDone(int n) => 'All $n phases done';
  static String doneOf(int done, int total) => '$done of $total done';
  static String current(int n, int total, String name) =>
      'Phase $n of $total · $name';
  static String givenToPhases(String given, String total) =>
      '$given of $total given to phases';
  static String unassigned(String amount) => '$amount UNASSIGNED';
  static String overPlan(String amount) => '$amount OVER';
  static const allAssigned = 'ALL ASSIGNED';
  static const planNoBudget =
      'Set a project budget to split it across phases.'; // invented

  // Notes under the list.
  static String orderClash(String first, String second) =>
      '$first now comes before $second but starts later. '
      'Open it to update the dates.';
  static String overlapClash(String first, String second) =>
      '$first runs into $second. Open it to update the dates.'; // invented

  // Add.
  static const addHint = 'Add a phase';
  static const addFieldLabel = 'New phase name';
  static const add = 'Add';
  static const addFooter =
      'NEW PHASES START AS SCHEDULED · OPEN ONE TO SET DATES AND BUDGET';
  static String suggestionsFor(String projectTypeLabel) =>
      'OFTEN IN ${projectTypeLabel.toUpperCase()} PROJECTS'; // invented wording
  static const suggestionsGeneric = 'OFTEN ADDED'; // invented

  // Delete + Undo.
  static String deleted(String name) => 'Deleted “$name”';
  // Confirm before delete (invented: the kit draws no confirm).
  static const deleteConfirmTitle = 'Delete this phase?'; // invented
  static const deleteConfirmBody =
      'Its budget items and notes stay on the project. '
      'You can undo this for a few seconds.'; // invented
  static const deleteConfirmAction = 'Delete'; // invented
  static const deletedSub = 'ITS BUDGET ITEMS STAY ON THE PROJECT';

  // States (invented: the kit draws none).
  static const emptyTitle = 'No phases yet';
  static const emptyBody =
      'Add the steps of this project in the order you will do them.';
  static const retry = 'Try again';
  static const loadError = 'We could not load the phases.';
  static const needsConnection =
      'Phases can be changed when you are back online.';
  static const couldNotSave = 'Could not save the phase. Try again.';
  static const couldNotAdd = 'Could not add the phase. Try again.';

  /// D7 board MxReorder `G12` (dates do not shift: Caleb, finding 20).
  static const orderSaved = 'Order saved';
  static const couldNotReorder = 'Could not move the phase. Try again.';
  static const couldNotDelete = 'Could not delete the phase. Try again.';
  static const couldNotRestore = 'Could not restore the phase. Try again.';

  // ── PhaseEdit ─────────────────────────────────────────────────────────────
  static const editTitle = 'Edit phase.';
  static const newTitle = 'New phase.'; // invented
  static const cancel = 'Cancel';
  static const save = 'Save phase';
  static const nameLabel = 'Phase name';
  static const nameRequired = 'Add a name.';
  static const namePlaceholder = 'e.g. Tile & fixtures';
  static const whatLabel = 'What happens';
  static const whatPlaceholder = 'What gets done in this phase';
  static const scheduleSection = 'Schedule';
  static const startsLabel = 'Starts';
  static const endsLabel = 'Ends';
  static const pickDate = 'Select'; // invented (empty date placeholder)
  static const budgetSection = 'Budget';
  static const setAsideLabel = 'Set aside for this phase';
  static const statusSection = 'Status';
  static const deleteThis = 'Delete this phase';
  static const deleteNote = 'BUDGET ITEMS AND NOTES STAY ON THE PROJECT';
  static const endsBeforeStart =
      'ENDS BEFORE IT STARTS — PICK A LATER END DATE';

  static String daysOnly(int days) => '$days ${days == 1 ? 'DAY' : 'DAYS'}';
  static String daysThenNext(int days, String next, String start) =>
      '${daysOnly(days)} · $next STARTS $start';
  static String daysRunsInto(int days, String next, String start) =>
      '${daysOnly(days)} · RUNS INTO $next (STARTS $start)';

  static String spent(String amount) => '$amount spent';
  static String leftInPhase(String left, int percent) =>
      '$left LEFT IN THIS PHASE · $percent% USED';
  static String overInPhase(String over) =>
      '$over OVER — RAISE IT OR MOVE MONEY FROM CONTINGENCY';

  static const helpPlannedOff =
      'PLANNED IS OFF — WORK ON THIS PHASE HAS STARTED';
  static const helpSkip =
      'STAYS IN THE LIST, CROSSED OUT · LEAVES THE PROGRESS BAR';
  static String helpDone(String? next) => next == null
      ? 'MARKS IT FINISHED'
      : 'MARKS IT FINISHED · ${next.toUpperCase()} BECOMES THE NEXT PHASE';

  // ── Panel in ProjectDetail ────────────────────────────────────────────────
  static const manage = 'Manage phases';
  static const tagDone = 'DONE';
  static const tagNow = 'NOW';
  static const tagSkip = 'SKIP';
  static const panelEmpty =
      'No phases yet. Add the first step of the project.'; // invented
  static String soFar(String amount) => '$amount SO FAR';
}
