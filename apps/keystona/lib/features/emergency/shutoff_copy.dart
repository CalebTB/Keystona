/// Copy for the shutoff detail screens and the Setup / Local sheets. Kit copy
/// is exact; lines the kit does not draw are marked "invented".
abstract final class ShutoffCopy {
  static const String controlMissing = 'Add what this controls.';
  static const String whereMissing = 'Add where it is.';
  static const String ampsBad = 'Use a whole number of amps.';
  static const String phoneBad = 'Use a 10-digit phone number.';
  static const backLabel = 'Emergency';
  static const edit = 'Edit';
  static const ready = 'READY';
  static const offlineNote = 'SAVED ON THIS PHONE · WORKS WITHOUT INTERNET';

  // ── Detail headings ───────────────────────────────────────────────────────
  static String eyebrow(String type) => switch (type) {
    'water' => 'WATER SHUTOFF',
    'gas' => 'GAS SHUTOFF',
    _ => 'ELECTRICAL PANEL',
  };

  static String heading(String type) => switch (type) {
    'water' => 'Turn off the water',
    'gas' => 'Turn off the gas',
    _ => 'Turn off the power',
  };

  static String stepLabel(int n) => 'Step $n';
  static const where = 'WHERE';
  static const how = 'HOW';
  static const howElectric = 'TURN OFF EVERYTHING';
  static const details = 'DETAILS';
  static const anythingElse = 'ANYTHING ELSE';
  static const wideShot = 'WIDE SHOT';
  static const closeUp = 'VALVE CLOSE-UP';
  static const panelPhoto = 'PANEL PHOTO'; // invented

  // ── Detail rows ───────────────────────────────────────────────────────────
  static const valve = 'VALVE';
  static const turn = 'TURN';
  static const tools = 'TOOLS';
  static const toolsNone = 'None needed';
  static const lastTested = 'LAST TESTED';
  static const lastChecked = 'LAST CHECKED';
  static const quarterTurn = '¼ turn';

  // ── Gas ───────────────────────────────────────────────────────────────────
  static const gasAlertTitle = 'Smell gas? Get out first.';
  static const gasAlertBody =
      'Don’t flip switches, light anything or use the garage door. Once '
      'you’re outside, call 911 or the gas company. Only shut it off if '
      'it’s safe to reach.';
  static const gasAlertButton = 'Call 911';
  static const gasKeepOffTitle = 'Don’t turn it back on yourself';
  static const gasKeepOffBody =
      'The gas company checks for leaks and relights the pilots on your '
      'furnace and water heater.';

  // ── Electrical ────────────────────────────────────────────────────────────
  static const waterWarningTitle = 'Standing water near the panel?';
  static const waterWarningBody =
      ' Don’t touch it. Call the power company to cut it at the meter.';
  static const breakerMapLabel = 'JUST ONE ROOM · FIND A BREAKER';
  static const allAreas = 'All';
  static const mainLabel = 'MAIN';
  static const wholeHouse = 'WHOLE HOUSE';
  static const breakerFootnote = 'TAP EDIT TO FIX A LABEL';
  static const noBreakers =
      'NO BREAKERS MAPPED YET · TAP EDIT TO ADD THEM'; // invented

  static String breakerCount(int n) => '$n ${n == 1 ? 'BREAKER' : 'BREAKERS'}';

  // ── Local shutoffs ────────────────────────────────────────────────────────
  static String localLabel(int n) => 'SHUT OFF JUST ONE AREA · $n';
  static const localBody =
      'For a leak in one spot. Water keeps running everywhere else.';
  static const addLocal = 'Add a local shutoff';

  // ── Calls ─────────────────────────────────────────────────────────────────
  static const pinnedPlumber = 'YOUR PINNED PLUMBER';
  static const pinnedElectrician = 'YOUR PINNED ELECTRICIAN';
  static const gasCompanyMeta = 'GAS COMPANY · LEAK LINE';
  static const powerCompanyTitle = 'Call the power company';
  static const powerCompanyMeta = 'OUTAGES + EMERGENCIES';
  static const gasCompanyTitle = 'Call the gas company'; // invented
  static const callFailed = "Couldn't open the phone."; // invented

  // ── States ────────────────────────────────────────────────────────────────
  static const errorMessage = "Couldn't load this shutoff.";
  static const notSetUpTitle = 'Not set up yet'; // invented
  static const notSetUpBody =
      'Add where it is and which way to turn it, so you are not '
      'searching in the dark.'; // invented
  static const setUpAction = 'Set it up';
  static const savedFailed = "Couldn't save. Try again."; // invented
  static const photoFailed = "A photo didn't upload."; // invented
  static const deleteFailed = "Couldn't delete. Try again."; // invented

  // ── Setup sheet ───────────────────────────────────────────────────────────
  static String setupTitle(String type, {required bool editing}) {
    final what = switch (type) {
      'water' => 'water shutoff',
      'gas' => 'gas shutoff',
      _ => 'electrical panel',
    };
    return '${editing ? 'Edit' : 'Set up'} $what.';
  }

  static const markReady = 'Mark as ready';
  static const save = 'Save';
  static const cancel = 'Cancel';

  static const gasNoteLead = 'Smell gas?';
  static const gasNoteBody =
      ' Leave the house and call 911 from outside. Only turn this off if '
      'it\'s safe to reach.';

  static const whereIsIt = 'WHERE IS IT';
  static String wherePlaceholder(String type) => switch (type) {
    'water' => 'e.g. Basement, on the pipe left of the water heater',
    'gas' => 'e.g. Outside, left side of the house at the gas meter',
    _ => 'e.g. Garage, on the wall next to the side door',
  };
  static const whereHelp =
      'THIS IS WHAT YOU\'LL READ FIRST IN AN EMERGENCY — BE SPECIFIC';

  static const valveType = 'VALVE TYPE';
  static const valveLever = 'Lever';
  static const valveBall = 'Ball valve';

  static const whichWay = 'WHICH WAY TO TURN IT';
  static const clockwise = 'Clockwise';
  static const counterclockwise = 'Counterclockwise';
  static const turnHelp =
      'A QUARTER TURN, UNTIL THE HANDLE IS CROSSWISE TO THE PIPE';

  static const toolsNeeded = 'TOOLS NEEDED';
  static const toolsPlaceholder = 'e.g. 12-inch adjustable wrench';
  static const toolsHelp = 'WHERE THE TOOL IS KEPT HELPS TOO';

  static const anythingElsePlaceholderGas =
      'e.g. Don\'t turn it back on yourself — call the gas company to relight the pilots';
  static const anythingElsePlaceholder = 'e.g. Sticks a little — turn firmly';
  static const anythingElseHelp = 'WARNINGS · TURNING IT BACK ON · WHO TO CALL';

  static const photos = 'PHOTOS';
  static const photosHelp = 'A PHOTO FINDS IT FASTER THAN WORDS IN THE DARK';
  static const slotWide = 'WIDE SHOT\nOF THE AREA';
  static const slotCloseup = 'CLOSE-UP\nOF THE VALVE';
  static const slotPanel = 'PHOTO\nOF THE PANEL'; // invented
  static const photoReplace = 'Replace photo'; // invented
  static const photoRemove = 'Remove photo'; // invented
  static const photoTitle = 'Photo'; // invented

  // Fields the kit does not draw but the call cards need (invented).
  static const gasCompany = 'GAS COMPANY (OPTIONAL)';
  static const gasCompanyPlaceholder = 'e.g. Valley Natural Gas';
  static const gasCompanyPhone = 'GAS COMPANY PHONE (OPTIONAL)';
  static const powerCompany = 'POWER COMPANY (OPTIONAL)';
  static const powerCompanyPlaceholder = 'e.g. Valley Power';
  static const powerCompanyPhone = 'POWER COMPANY PHONE (OPTIONAL)';
  static const phonePlaceholder = '(256) 555-0100';

  // Electrical form fields the kit does not draw (invented).
  static const mainAmps = 'MAIN BREAKER SIZE (AMPS)';
  static const mainAmpsPlaceholder = 'e.g. 200';
  static const mainWhere = 'WHERE THE MAIN BREAKER IS';
  static const mainWherePlaceholder = 'e.g. At the top of the panel';
  static const breakers = 'BREAKERS';
  static const addBreaker = 'Add a breaker';
  static const breakerNumber = 'NO.';
  static const breakerLabel = 'WHAT IT RUNS';
  static const breakerLabelPlaceholder = 'e.g. Kitchen counters';
  static const breakerAmps = 'AMPS';
  static const breakerArea = 'AREA';
  static const removeBreaker = 'Remove breaker';

  // ── Local sheet ───────────────────────────────────────────────────────────
  static String localTitle({required bool editing}) =>
      editing ? 'Edit local shutoff.' : 'Add a local shutoff.';
  static const localNoteLead = 'Water · your ';
  static const localNoteStrong = 'main shutoff';
  static const localNoteTail = ' stays first on the page.';
  static const control = 'WHAT DOES IT CONTROL';
  static const controlPlaceholder = 'e.g. Upstairs bathroom';
  static const controlChips = [
    'Bathroom',
    'Toilet',
    'Kitchen sink',
    'Washer',
    'Water heater',
    'Irrigation',
    'Outdoor spigot',
  ];
  static const localWherePlaceholder =
      'e.g. Behind the toilet, low on the wall';
  static const handle = 'HANDLE';
  static const handleOval = 'Oval knob';
  static const handleLever = 'Lever';
  static const handleWheel = 'Wheel';
  static const localTurnHelp =
      'RIGHTY-TIGHTY · LEVERS GO CROSSWISE TO THE PIPE';
  static const localNotesPlaceholder = 'e.g. Sticks a little — turn firmly';
  static const localPhoto = 'PHOTO';
  static const slotLocalWhere = 'WHERE IT IS';
  static const deleteLocal = 'Delete this shutoff'; // invented
  static const deleteTitle = 'Delete this shutoff?'; // invented
  static const deleteBody = 'The photos go with it.'; // invented
  static const deleteConfirm = 'Delete';
  static const deletedSnack = 'Local shutoff deleted'; // invented
}
