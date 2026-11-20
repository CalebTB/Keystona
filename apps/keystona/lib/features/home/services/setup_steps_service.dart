import '../models/home_snapshot.dart';

/// Builds the setup checklist (D3). One four-step model; day one shows three
/// until the first system exists, then "Review your reminders" joins.
abstract final class SetupStepsService {
  static const int shutoffTotal = 3;
  static const List<String> _shutoffOrder = ['water', 'gas', 'electrical'];
  static const Map<String, String> _shutoffWord = {
    'water': 'WATER',
    'gas': 'GAS',
    'electrical': 'ELECTRIC',
  };

  static const int minutesSystems = 3;
  static const int minutesReminders = 2;
  static const int minutesShutoffs = 2;
  static const int minutesDocument = 1;

  /// Steps for [counts]. Day one (nothing added) uses the day-one titles and
  /// hints; afterwards the guide titles. [remindersReviewed] comes from
  /// `profiles.reminders_reviewed_at`.
  static List<SetupStep> build(
    HomeCounts counts, {
    required bool remindersReviewed,
  }) {
    final haveSystems = counts.systems + counts.appliances > 0;
    final dayOne =
        !haveSystems &&
        counts.documents == 0 &&
        counts.shutoffsComplete.isEmpty;
    final shutoffsDone = counts.shutoffsComplete.length >= shutoffTotal;
    return [
      SetupStep(
        id: SetupStepId.systems,
        title: dayOne ? "Add your home's systems" : 'Scan your systems',
        meta: haveSystems && counts.systemNames.isNotEmpty
            ? '${counts.systemNames.take(2).join(' + ').toUpperCase()} ADDED'
            : 'HVAC, WATER HEATER, ROOF · $minutesSystems MIN',
        nextLine: 'ADD YOUR SYSTEMS',
        minutes: minutesSystems,
        done: haveSystems,
        progress: haveSystems ? 1 : 0,
      ),
      if (haveSystems)
        SetupStep(
          id: SetupStepId.reminders,
          title: 'Review your reminders',
          meta: remindersReviewed
              ? 'REMINDERS REVIEWED'
              : 'WE SUGGESTED ${counts.remindersSuggested} · '
                    '$minutesReminders MIN',
          nextLine: 'REVIEW YOUR REMINDERS',
          minutes: minutesReminders,
          done: remindersReviewed,
          progress: remindersReviewed ? 1 : 0,
        ),
      SetupStep(
        id: SetupStepId.shutoffs,
        title: dayOne ? 'Set up emergency shutoffs' : 'Find your shutoffs',
        meta: _shutoffMeta(counts.shutoffsComplete),
        nextLine: _shutoffNext(counts.shutoffsComplete),
        minutes: minutesShutoffs,
        done: shutoffsDone,
        progress: (counts.shutoffsComplete.length / shutoffTotal).clamp(0, 1),
      ),
      SetupStep(
        id: SetupStepId.document,
        title: 'Add one document',
        meta: counts.documents > 0
            ? 'DOCUMENT ADDED'
            : dayOne
            ? 'A WARRANTY OR INSPECTION · $minutesDocument MIN'
            : 'YOUR INSPECTION REPORT IS A GOOD FIRST ONE',
        nextLine: 'ADD ONE DOCUMENT',
        minutes: minutesDocument,
        done: counts.documents > 0,
        progress: counts.documents > 0 ? 1 : 0,
      ),
    ];
  }

  static List<String> _done(List<String> complete) => [
    for (final t in _shutoffOrder)
      if (complete.contains(t)) _shutoffWord[t]!,
  ];

  static List<String> _left(List<String> complete) => [
    for (final t in _shutoffOrder)
      if (!complete.contains(t)) _shutoffWord[t]!,
  ];

  /// "A, B AND C" style list with "AND" before the last item.
  static String joinWords(List<String> words) {
    if (words.length <= 1) return words.join();
    return '${words.sublist(0, words.length - 1).join(', ')} '
        'AND ${words.last}';
  }

  static String _shutoffMeta(List<String> complete) {
    final done = _done(complete);
    if (done.isEmpty) return 'WATER, GAS, ELECTRIC · $minutesShutoffs MIN';
    final left = _left(complete);
    if (left.isEmpty) return 'WATER, GAS, ELECTRIC DONE';
    return '${joinWords(done)} DONE · ${joinWords(left)} LEFT';
  }

  static String _shutoffNext(List<String> complete) {
    final left = _left(complete);
    if (left.isEmpty || left.length == shutoffTotal) {
      return 'FIND YOUR SHUTOFFS';
    }
    return 'FIND YOUR ${joinWords(left)} SHUTOFFS';
  }

  /// The day-one checklist for an account with no home yet: nothing is
  /// added, so every step is open.
  static List<SetupStep> dayOne() =>
      build(const HomeCounts(), remindersReviewed: false);

  static int doneCount(List<SetupStep> steps) =>
      steps.where((s) => s.done).length;

  static bool isComplete(List<SetupStep> steps) =>
      steps.isNotEmpty && steps.every((s) => s.done);

  /// The first step not done, or null when finished.
  static SetupStep? next(List<SetupStep> steps) {
    for (final s in steps) {
      if (!s.done) return s;
    }
    return null;
  }

  /// Minutes the unfinished steps take, summed.
  static int minutesLeft(List<SetupStep> steps) =>
      steps.where((s) => !s.done).fold(0, (sum, s) => sum + s.minutes);

  /// "ABOUT 6 MIN LEFT".
  static String minutesLeftLabel(List<SetupStep> steps) =>
      'ABOUT ${minutesLeft(steps)} MIN LEFT';

  /// "1 of 4 done" (the card); the day-one bar shows it uppercase.
  static String doneLabel(List<SetupStep> steps) =>
      '${doneCount(steps)} of ${steps.length} done';

  /// "2 steps left · about 3 min" (the Sparse one-liner).
  static String leftLine(List<SetupStep> steps) {
    final n = steps.where((s) => !s.done).length;
    return '$n ${n == 1 ? 'step' : 'steps'} left · '
        'about ${minutesLeft(steps)} min';
  }

  /// Full-width CTA label of the day-one card.
  static String ctaLabel(List<SetupStep> steps) {
    final step = next(steps);
    if (step == null) return 'See my home';
    return switch (step.id) {
      SetupStepId.systems => 'Start with your systems',
      SetupStepId.reminders => 'Review your reminders',
      SetupStepId.shutoffs => 'Set up your shutoffs',
      SetupStepId.document => 'Add a document',
    };
  }
}
