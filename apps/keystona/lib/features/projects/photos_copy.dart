/// Copy of the Projects photo screens. Kit text is exact (ProjectPhotos,
/// PhotoCompare, PairMaker, PairAlign, PhotoViewer); lines marked INVENTED
/// are not drawn in the kit.
abstract final class PhotosCopy {
  // ProjectPhotos
  static const title = 'Photos';
  static const add = 'Add';
  static const viewGrid = 'Grid';
  static const viewPairs = 'Pairs';
  static const viewTimeline = 'Timeline';
  static const now = 'NOW';
  static const more = 'MORE';
  static const emptyPhase = 'Add photos when it starts';
  static const makePair = 'Make a pair';
  static const makePairHint = 'PICK A BEFORE AND AN AFTER · WE LINE THEM UP';
  static const takeTheAfter = 'Take the after';
  static const afterNeeded = 'AFTER NEEDED';
  static const before = 'BEFORE';
  static const after = 'AFTER';
  static const unnamedPair = 'Untitled pair'; // INVENTED
  static const noPhase = 'NO PHASE'; // INVENTED

  // Empty state (Empty States Catalog, Project Detail - Photos)
  static const emptyTitle = 'Document your progress with before & after photos';
  static const emptySubtitle =
      'Capture each phase of your project. Photos are saved to your project timeline.';
  static const emptyAction = '+ Add Photo';
  static const pairsEmpty = 'No pairs yet'; // INVENTED

  // Errors and toasts (INVENTED)
  static const loadError = 'We couldn\'t load your photos.';
  static const offline = 'Photos need a connection to change.';
  static const uploadFailed = 'The photo didn\'t upload. Try again.';
  static const photoAdded = 'Photo added.';
  static const photoDeleted = 'Photo deleted.';
  static const saveFailed = 'That didn\'t save. Try again.';
  static const pairDeleted = 'Pair deleted.';
  static const pairSaved = 'Pair saved.';
  static const coverSet = 'Project cover updated.';
  static const shareFailed = 'We couldn\'t make the photo. Try again.'; // (invented)
  static const undoFailed = 'We couldn\'t bring it back.';

  // Add sheet (INVENTED)
  static const addTitle = 'Add a photo';
  static const addTypeLabel = 'WHAT IS IT';
  static const addCamera = 'Take a photo';
  static const addLibrary = 'Choose from library';
  static const typeBefore = 'Before';
  static const typeAfter = 'After';
  static const typeProgress = 'Progress';

  // PhotoViewer
  static const setCover = 'Set as cover';
  static const coverPhoto = 'Cover photo ✓';
  static const editCaption = 'Edit caption';
  static const delete = 'Delete';
  static const captionTitle = 'Caption'; // INVENTED
  static const captionLabel = 'CAPTION'; // INVENTED
  static const captionSave = 'Save'; // INVENTED
  static const viewerHidden = 'TAP TO SHOW CONTROLS · SWIPE DOWN TO CLOSE';
  static const noCaption = 'Photo'; // INVENTED

  // PhotoCompare
  static const compareBack = 'Photos';
  static const dragToCompare = 'DRAG TO COMPARE';
  static const allAfter = 'ALL AFTER';
  static const allBefore = 'ALL BEFORE';
  static const share = 'Share';
  static const projectCover = 'Project cover ✓';
  static const prevPair = 'Previous pair';
  static const nextPair = 'Next pair';
  static const compareMissing = 'We couldn\'t find that pair.'; // INVENTED
  static const pairActions = 'This pair'; // INVENTED
  static const rename = 'Rename'; // INVENTED
  static const changePhotos = 'Change the photos';
  static const deletePair = 'Delete pair'; // INVENTED

  // PairMaker / PairAlign
  static const cancel = 'Cancel';
  static const newPair = 'New pair.';
  static const next = 'Next';
  static const savePair = 'Save pair';
  static const stepBefore = 'BEFORE';
  static const stepAfter = 'AFTER';
  static const stepLineUp = 'LINE UP';
  static const pickBelow = 'Pick below';
  static const slotNext = 'Next';
  static const pickBeforePrompt = 'Pick the before — the earliest shot of the spot.';
  static const takeAfterNow = 'Take the after now';
  static const takeAfterHint = 'THE BEFORE SHOWS AS A GHOST SO YOU CAN LINE IT UP';
  static const sameSpot = 'SAME SPOT?';
  static const slide = 'Slide';
  static const fade = 'Fade';
  static const fadeLabel = 'Fade between before and after';
  static const nameLabel = 'NAME THIS PAIR';
  static const nameHint = 'e.g. Vanity wall';
  static const nameHelper = 'SHOWS UNDER THE PAIR AND IN THE SLIDER';
  static const nameSuggestions = ['Vanity wall', 'Shower niche', 'Doorway'];
  static const coverToggle = 'Make it the project cover';
  static const coverToggleHint = 'SHOWS ON THE PROJECTS LIST';
  static const pairLoadError = 'We couldn\'t open that pair.'; // INVENTED

  // Detail panel
  static const beforeAfter = 'Before & after';

  static String afterPrompt(String? beforeDate) =>
      'Now pick the after. Only photos taken after ${beforeDate ?? 'the before'} can be used.';

  static String seeAll(int n) => n == 1 ? 'See the photo' : 'See all $n photos';
  static String pairsTab(int n) => '$viewPairs · $n';
  static String daysApart(int n) => n == 1 ? '1 day apart' : '$n days apart';
  static String gapDays(int n) => n == 1 ? '1 DAY' : '$n DAYS';
  static String moreN(int n) => '+$n';
  static String tooEarly(int n) => '$n TOO EARLY';
  static String photosCount(int n) => n == 1 ? '1 PHOTO' : '$n PHOTOS';
  static String ofCount(int i, int n) => '$i OF $n';
  static String beforeDay(int d) => 'BEFORE · DAY $d';
  static String afterDay(int d) => 'AFTER · DAY $d';
  static const tryAgain = 'Try again';
  static const notAvailable = 'Not available';
  static String pairsCount(int n) => n == 1 ? '1 PAIR' : '$n PAIRS';
  static String photoLabel(String? tag, String date) =>
      tag == null ? 'Photo, $date' : '$tag photo, $date';
}
