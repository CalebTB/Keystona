import '../../core/widgets/upgrade_sheet.dart';
import '../subscription/models/free_limits.dart';
import 'models/project.dart';
import 'services/project_limit.dart';

/// Copy of the Projects tab, new project, detail and finished screens.
///
/// Kit copy is exact. Lines marked (invented) are not drawn in the kit and
/// are listed in the sprint report.
abstract final class ProjectsCopy {
  // ── Projects tab ──────────────────────────────────────────────────────────
  static const title = 'Projects';
  static const newProjectLabel = 'New project';
  static const searchHint = 'Search projects and contractors'; // (kit adds "receipts")
  static const searchLabel = 'Search projects';
  static const inProgress = 'IN PROGRESS';
  static const later = 'LATER';
  static const sortNeedsLook = 'Needs a look first';
  static const sortTarget = 'Soonest target'; // (invented)
  static const sortName = 'A to Z'; // (invented)
  static const sortTitle = 'Sort projects'; // (invented)
  static const nextStepEyebrow = 'NEXT STEP';
  static const snooze = 'Snooze';
  static const dialFailed = 'Couldn’t open the phone. Try again.'; // (invented)
  static const snoozeFailed = 'Couldn’t snooze the step. Try again.'; // (invented)
  static String snoozed(int days) =>
      days == 1 ? 'Snoozed for 1 day' : 'Snoozed for $days days'; // (invented)
  static const openProject = 'Open project'; // (invented)
  static const noMatchTitle = 'No projects match'; // (invented)
  static const noMatchBody = 'Try a different name or contractor.'; // (invented)
  static const loadError = 'Couldn’t load your projects.'; // (invented)
  static const finishedWord = 'Finished';
  static const noProperty =
      'Add your home first, then projects will live here.'; // (invented)

  static String moreSteps(int n) =>
      n == 1 ? '1 more step across your projects' : '$n more steps across your projects';

  static String callLabel(String name) => 'Call $name';

  static String inProgressCount(int n) => '$inProgress · $n';
  static String laterCount(int n) => '$later · $n';

  static String completedThisYear(int n) =>
      n == 1 ? '1 project completed this year' : '$n projects completed this year';

  static String finishedRow(int n) => '$finishedWord · $n';

  static String yearEyebrow(int year, String spent) =>
      '$year · $spent SPENT ON PROJECTS';

  static String headerSub({
    required int inProgress,
    required int behind,
    required int slipping,
  }) {
    final parts = ['$inProgress in progress'];
    if (behind > 0) parts.add('$behind behind');
    if (slipping > 0) parts.add('$slipping slipping');
    return parts.join(' · ');
  }

  // ── Empty showcase ────────────────────────────────────────────────────────
  static const emptyEyebrow = 'NO PROJECTS YET';
  static const exampleTag = 'EXAMPLE';
  static const exampleName = 'Kitchen refresh';
  static const exampleMeta = 'IN PROGRESS · TARGET DEC 12';
  static const examplePhase = 'Phase 2 of 4 · Cabinets';
  static const exampleSpent = r'$3,200';
  static const exampleOf = r'of $5,000';
  static const emptyTitle = 'Plan your first project';
  static const emptyBody =
      'Keep the budget, phases, receipts and before & after photos for any '
      'project in one place — and on your home’s record when you’re done.';
  static const typesEyebrow = 'OR START FROM A TYPE · PHASES INCLUDED';

  /// Tile label and the `project_type` it starts.
  static const typeTiles = [
    (label: 'Bathroom', type: 'bathroom_remodel'),
    (label: 'Kitchen', type: 'kitchen_remodel'),
    (label: 'Deck', type: 'deck_build'),
    (label: 'Roof', type: 'roofing'),
    (label: 'Flooring', type: 'flooring'),
    (label: 'Paint', type: 'painting'),
  ];

  static String get planNote => ProjectLimit.planNote.toUpperCase();

  // ── Free-plan limit (invented) ────────────────────────────────────────────
  static const limitKey = 'project_limit';
  /// 2 projects TOTAL, whatever their status (so the copy never says that
  /// finished projects are free).
  static const UpgradeSheetConfig limitSheet = UpgradeSheetConfig(
    eyebrow:
        'FREE PLAN · ${FreeLimits.projects} OF ${FreeLimits.projects} '
        'PROJECTS',
    headline: 'You already have ${FreeLimits.projects} projects',
    body:
        'Free covers ${FreeLimits.projects} projects in total, finished ones '
        'included. Premium has no limit, and nothing you added goes away.',
    ctaLabel: 'Unlimited projects with Premium',
    triggerKey: limitKey,
  );

  // ── Detail ────────────────────────────────────────────────────────────────
  static const backToProjects = 'Projects';
  static const edit = 'Edit';
  static const addPhoto = 'PHOTO';
  static const nextStep = 'NEXT STEP';
  static const more = 'MORE';
  static const tabPhases = 'Phases';
  static const tabBudget = 'Budget';
  static const tabPhotos = 'Photos';
  static const notFoundTitle = 'Project not found'; // (invented)
  static const notFoundBody = 'This project was removed.'; // (invented)
  static const detailError = 'Couldn’t load this project.'; // (invented)
  static const stepDone = 'DONE';
  static const needsConnection =
      'You’re offline. Connect to the internet to make changes.';
  static const saveFailed = 'Couldn’t save the project. Try again.'; // (invented)
  static const stepFailed = 'Couldn’t update the step. Try again.'; // (invented)

  static String tabWithCount(String label, int? n) =>
      n == null ? label : '$label · $n';

  static String markDone(String title) => 'Mark done: $title';
  static String markNotDone(String title) => 'Mark not done: $title';
  static String stepMarkedDone(String title) => 'Marked done: $title'; // (invented)

  // ── Edit menu (invented) ──────────────────────────────────────────────────
  static const menuTitle = 'This project';
  static const menuEdit = 'Edit details';
  static const menuStart = 'Start the project';
  static const menuHold = 'Put on hold';
  static const menuResume = 'Resume';
  static const menuFinish = 'Mark finished';
  static const menuReopen = 'Reopen project';
  static const menuDelete = 'Delete project';

  // ── Finish flow (invented) ────────────────────────────────────────────────
  static const finishTitle = 'Mark project finished';
  static const finishConfirm = 'Mark finished';
  static const finishNotNow = 'Not yet';
  static const finishBody =
      'It moves to Finished and keeps its photos, receipts and notes.';
  static const finishAllDone = 'Every phase is done.';
  static const finishFailed = 'Couldn’t finish the project. Try again.';
  static const finishedSnack = 'Project finished';
  static const reopenedSnack = 'Project reopened';
  static const startedSnack = 'Project started';
  static const heldSnack = 'Project on hold';
  static const resumedSnack = 'Project resumed';

  // ── Delete (invented) ─────────────────────────────────────────────────────
  static const deleteTitle = 'Delete this project?';
  static const deleteBody =
      'Its phases, budget, photos, contractors, notes and documents links go '
      'with it. You can undo for a few seconds.';
  static const deleteConfirm = 'Delete';
  static const deleteCancel = 'Keep it';
  static const deleteFailed = 'Couldn’t delete the project. Try again.';
  static const deletedSnack = 'Project deleted';
  static const restoreFailed = 'Couldn’t restore the project. Try again.';

  // ── Finished ──────────────────────────────────────────────────────────────
  static const share = 'Share';
  static const shareSoon = 'Sharing is coming soon'; // (invented)
  static const bannerBody = 'Saved to your home’s record and History Report.';
  static const photosTab = 'Photos';
  static const plannedLabel = 'PHASES';
  static const moneyEyebrow = 'WHERE THE MONEY WENT';
  static const fullBudget = 'Full budget';
  static const workedEyebrow = 'WHO WORKED ON IT';
  static const nextTimeEyebrow = 'NEXT TIME';
  static const nextTimeTitle = 'Next time';
  static const nextTimeEmpty = 'Add a note for next time'; // (invented)
  static const nextTimeHint = 'What would you do differently?'; // (invented)
  static const nextTimeSave = 'Save';
  static const dragToCompare = 'DRAG TO COMPARE ›';
  static const finishedListEyebrow = 'FINISHED';
  static const finishedEmpty = 'Nothing finished yet'; // (invented)
  static const finishedEmptyBody =
      'Projects you mark finished show up here.'; // (invented)
  static const nextStepsTitle = 'Next steps'; // (invented)
  static const nextStepsEyebrow = 'ACROSS YOUR PROJECTS'; // (invented)
  static const nextStepsEmpty = 'Nothing waiting on you'; // (invented)
  static const nextStepsEmptyBody =
      'When a project needs a decision, a call or a date moved, it shows up here.'; // (invented)

  static String finishedEyebrow(String date, String? took) =>
      took == null ? 'FINISHED $date' : 'FINISHED $date · TOOK $took';

  static String underBudget(String amount) => 'Done — and $amount under budget';
  static String overBudget(String amount) => 'Done — $amount over budget';
  static const onBudget = 'Done — right on budget';
  static const doneNoBudget = 'Done';

  // ── Form ──────────────────────────────────────────────────────────────────
  static const formTitleNew = 'New project';
  static const formTitleEdit = 'Edit project'; // (invented)
  static const cancel = 'Cancel';
  static const save = 'Save';
  static const coverTag = 'COVER PHOTO';
  static const beforeTag = 'BEFORE PHOTO';
  static const nameLabel = 'Name';
  static const nameHint = 'e.g. Hall bath refresh';
  static const kindLabel = 'WHAT KIND';
  static const whoLabel = 'WHO’S DOING IT';
  static const startLabel = 'Start';
  static const finishLabel = 'Target finish';
  static const datePlaceholder = 'MM / DD';
  static const totalLabel = 'Budget total';
  static const totalHint = r'$0';
  static const cushionLabel = 'CUSHION';
  static const roughNumber = 'A ROUGH NUMBER IS FINE';
  static const phasesEyebrow = 'START WITH THESE PHASES';
  static const phasesNote = 'EDIT ANY TIME';
  static const linkEyebrow = 'LINK IT TO';
  static const linkAdd = 'A system or appliance';
  static const linkSheetTitle = 'Link it to'; // (invented)
  static const linkNone = 'Nothing to link yet'; // (invented)
  static const linkRemove = 'Remove link'; // (invented)
  static const endBeforeStart = 'ENDS BEFORE IT STARTS — PICK A LATER DATE'; // (invented)
  static const budgetInvalid = 'ENTER A NUMBER LIKE 6500'; // (invented)
  static const formNotSaved = 'Couldn’t save. Check the dates and budget.'; // (invented)
  static const photoUploadFailed =
      'Project saved, but a photo didn’t upload. Add it from the project.'; // (invented)

  static const kinds = ProjectKinds.all;
  static const whos = [
    (value: 'diy', label: 'Me (DIY)'),
    (value: 'contractor', label: 'A contractor'),
    (value: 'mixed', label: 'Both'),
  ];
  static const cushions = [
    (value: 0, label: 'None'),
    (value: 10, label: '10%'),
    (value: 15, label: '15%'),
  ];

  static String weeks(String duration) => duration.toUpperCase();

  static String cushionHelp(String setAside, String toPlan) =>
      '$setAside SET ASIDE FOR SURPRISES · $toPlan TO PLAN WITH';

  static String phaseHelp(String? kind) {
    final word = switch (kind) {
      'renovation' => 'A RENOVATION TEMPLATE',
      'repair' => 'A REPAIR TEMPLATE',
      'upgrade' => 'AN UPGRADE TEMPLATE',
      'outdoor' => 'AN OUTDOOR TEMPLATE',
      _ => 'A TEMPLATE',
    };
    return '$word · BUDGET SPLIT IS A GUESS FROM SIMILAR PROJECTS';
  }
}
