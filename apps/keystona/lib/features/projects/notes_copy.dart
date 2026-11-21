/// Copy for ProjectNotes (5.19) and the note editor. Lines marked "invented"
/// are not drawn in the kit.
abstract final class NotesCopy {
  static const panelEmpty = 'NOTHING YET · JOT A NOTE'; // invented
  static const panelError = 'COULD NOT LOAD'; // invented
  static const title = 'Notes';
  static const loadError = "We couldn't load the notes."; // invented
  static const needsConnection =
      'You are offline. Try again once you are connected.'; // invented
  static const saveFailed = "Couldn't save that. Try again."; // invented

  static String counts(int notes, int decisions, int followUps) =>
      '$notes ${notes == 1 ? 'NOTE' : 'NOTES'} · $decisions '
      '${decisions == 1 ? 'DECISION' : 'DECISIONS'} · $followUps TO FOLLOW UP';

  // Composer
  static const composerHint = 'What happened today?';
  static const post = 'Post';
  static const attachPhoto = 'Add a photo'; // invented a11y label
  static String photosQueued(int n) => '$n photo${n == 1 ? '' : 's'}';
  static const noPhase = 'No phase'; // invented
  static const changeKind = 'Change the kind of note'; // invented a11y
  static const changePhase = 'Change the phase'; // invented a11y

  // Filters
  static const filterAll = 'All';
  static const filterDecisions = 'Decisions';
  static const filterFollowUp = 'Follow up';
  static const filterPhotos = 'With photos';

  // Cards
  static const pinned = 'PINNED';
  static const followUpDone = 'DONE'; // invented
  static const markDone = 'Mark done'; // invented
  static const pin = 'Pin'; // invented
  static const unpin = 'Unpin'; // invented
  static const edit = 'Edit'; // invented
  static const reopen = 'Reopen'; // invented

  // Empty
  static const emptyTitle = 'No notes yet'; // invented
  static const emptyBody =
      'Jot down what was decided, what is waiting on someone, and what you '
      'noticed. Everything stays with this project.'; // invented
  static const filterEmptyDecisions = 'No decisions yet.';
  static const filterEmptyFollowUp = 'Nothing to follow up.'; // invented
  static const filterEmptyPhotos = 'No notes with photos yet.'; // invented

  // Editor sheet
  static const editTitle = 'Edit note'; // invented
  static const save = 'Save';
  static const cancel = 'Cancel';
  static const fieldTitle = 'Title';
  static const fieldBody = 'Note';
  static const addNote = 'Write a note.';
  static const fieldPhase = 'Phase';
  static const fieldContractor = 'Contractor'; // invented
  static const fieldDocument = 'Document'; // invented
  static const none = 'None'; // invented
  static const pinField = 'Pin to the top'; // invented
  static const pinOn = 'SHOWS FIRST IN THE LIST'; // invented
  static const pinOff = 'KEPT IN DATE ORDER'; // invented
  static const delete = 'Delete this note';
  static String deletedSnack(String title) => 'Note deleted: $title';
}
