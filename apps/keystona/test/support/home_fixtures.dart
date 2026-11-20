import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/models/home_task.dart';
import 'package:keystona/features/home/services/setup_steps_service.dart';

/// One [HomeSnapshot] per Home state, with the numbers the kit draws
/// (design/screens/s06-home-tab). "Today" differs per state, as in the kit.
abstract final class HomeFixtures {
  static const String address = '1428 Elm Hollow';

  static HomeTask _task(
    String id,
    String name,
    DateTime due, {
    int? minutes,
    double? cost,
    String? item,
    String? category,
    String? description,
    String? diyOrPro,
    List<String> tools = const [],
  }) => HomeTask(
    id: id,
    name: name,
    dueDate: due,
    estimatedMinutes: minutes,
    estimatedCost: cost,
    itemName: item,
    category: category,
    description: description,
    diyOrPro: diyOrPro,
    toolsNeeded: tools,
  );

  static const String gutterConsequence =
      'Clogged gutters overflow onto the fascia and foundation. '
      'Skipping it risks about \$200 in repairs.';

  static const List<HomeInsight> _kitInsights = [
    HomeInsight(
      id: 'lifespan-wh',
      kind: HomeInsightKind.lifespan,
      eyebrow: 'DUE SOON',
      title: 'Water heater nearing end of life',
      detail: '12 of 15 years · start pricing',
    ),
    HomeInsight(
      id: 'seasonal',
      kind: HomeInsightKind.seasonal,
      eyebrow: 'SEASONAL · 3 OF 7',
      title: 'Fall prep checklist',
      detail: 'Winterize before the first freeze',
    ),
    HomeInsight(
      id: 'warranty-dw',
      kind: HomeInsightKind.warranty,
      eyebrow: 'IN 45 DAYS',
      title: 'Dishwasher warranty ending',
      detail: 'Book a checkup while covered',
    ),
  ];

  static const HomeBanner insuranceTomorrow = HomeBanner(
    id: 'insurance',
    kind: HomeBannerKind.insurance,
    tone: HomeBannerTone.urgent,
    eyebrow: 'RENEWS TOMORROW',
    title: 'Home insurance · Statewide Mutual',
    detail: 'Upload the new declarations page',
  );

  static const HomeBanner insuranceExpired = HomeBanner(
    id: 'insurance',
    kind: HomeBannerKind.insurance,
    tone: HomeBannerTone.urgent,
    eyebrow: 'NO NEW POLICY SINCE OCT 13',
    title: 'Home insurance · Statewide Mutual',
    detail: 'Upload the renewal or call your agent',
  );

  static const HomeBanner emergencyInfo = HomeBanner(
    id: 'emergency',
    kind: HomeBannerKind.emergency,
    tone: HomeBannerTone.warning,
    eyebrow: 'EMERGENCY INFO',
    title: '2 of 3 shutoffs missing',
    detail: 'Gas and electric aren’t set up',
  );

  static const HomeBanner freezeTonight = HomeBanner(
    id: 'freeze',
    kind: HomeBannerKind.freeze,
    tone: HomeBannerTone.urgent,
    eyebrow: 'FREEZE TONIGHT · 24°F',
    title: 'Drain the outdoor faucets before dark',
    detail: 'Takes 10 minutes · shutoff is in the basement',
  );

  static const HomeCounts _fullHome = HomeCounts(
    systems: 5,
    appliances: 5,
    documents: 12,
    shutoffsComplete: ['water', 'gas', 'electrical'],
    aging: 1,
    remindersSuggested: 24,
    systemNames: ['Furnace', 'Water heater'],
  );

  static List<SetupStep> _doneSteps(HomeCounts c) =>
      SetupStepsService.build(c, remindersReviewed: true);

  static List<HomeTask> _upcoming(DateTime today) => [
    _task(
      't-smoke',
      'Test smoke & CO detectors',
      DateTime(today.year, today.month, today.day),
      minutes: 10,
    ),
    _task(
      't-filter',
      'Replace HVAC air filter',
      DateTime(today.year, today.month, today.day + 3),
      minutes: 15,
      cost: 25,
    ),
    _task(
      't-flush',
      'Flush water heater sediment',
      DateTime(today.year, today.month, today.day + 9),
      minutes: 45,
    ),
  ];

  /// Day one, 0 of 3 (kit 2.1).
  static HomeSnapshot emptyPlain() {
    const counts = HomeCounts();
    return HomeSnapshot(
      firstName: 'Caleb',
      now: DateTime(2026, 10, 4, 9),
      propertyId: 'property-1',
      address: address,
      counts: counts,
      score: const HomeScore(propertyAgeDays: 1),
      setupSteps: SetupStepsService.build(counts, remindersReviewed: false),
    );
  }

  /// Signed up but no home yet (the new@ test account): the day-one
  /// checklist with no property, the way the repository builds it.
  static HomeSnapshot noHome() => HomeSnapshot(
    firstName: 'Nora',
    now: DateTime(2026, 11, 20, 10),
    setupSteps: SetupStepsService.dayOne(),
  );

  /// 1 of 4 done (kit 2.24).
  static HomeSnapshot midSetup() {
    const counts = HomeCounts(
      systems: 2,
      shutoffsComplete: ['water'],
      remindersSuggested: 24,
      systemNames: ['Furnace', 'Water heater'],
    );
    return HomeSnapshot(
      firstName: 'Caleb',
      now: DateTime(2026, 10, 5, 9),
      propertyId: 'property-1',
      address: address,
      counts: counts,
      score: const HomeScore(emerg: 20, propertyAgeDays: 5),
      setupSteps: SetupStepsService.build(counts, remindersReviewed: false),
    );
  }

  /// 2 steps left, day 19 (kit 2.25).
  static HomeSnapshot sparse() {
    const counts = HomeCounts(
      systems: 2,
      shutoffsComplete: ['water'],
      remindersSuggested: 24,
      systemNames: ['Furnace', 'Water heater'],
    );
    final now = DateTime(2026, 10, 24, 9);
    return HomeSnapshot(
      firstName: 'Caleb',
      now: now,
      propertyId: 'property-1',
      address: address,
      counts: counts,
      score: const HomeScore(
        maint: 100,
        docs: 27,
        emerg: 20,
        propertyAgeDays: 19,
      ),
      setupSteps: SetupStepsService.build(counts, remindersReviewed: true),
      upcoming: [
        _task(
          't-filter',
          'Replace HVAC air filter',
          DateTime(2026, 10, 17),
          minutes: 15,
          cost: 25,
        ),
        _task(
          't-flush',
          'Flush water heater sediment',
          DateTime(2026, 10, 26),
          minutes: 45,
        ),
      ],
      upcomingCount: 2,
      insights: const [
        HomeInsight(
          id: 'emergency',
          kind: HomeInsightKind.emergency,
          eyebrow: 'EMERGENCY INFO',
          title: '2 of 3 shutoffs missing',
          detail: 'Know where they are before you need them',
        ),
      ],
      seasonName: 'fall',
      seasonTaskCount: 2,
    );
  }

  /// Healthy main screen, 82 with one overdue task (kit 2.2).
  static HomeSnapshot healthy() {
    final now = DateTime(2026, 10, 4, 9);
    return HomeSnapshot(
      firstName: 'Caleb',
      now: now,
      propertyId: 'property-1',
      address: address,
      counts: _fullHome,
      score: const HomeScore(
        composite: 82,
        maint: 78,
        docs: 91,
        emerg: 80,
        trendDelta: 4,
        propertyAgeDays: 400,
        withheld: false,
      ),
      setupSteps: _doneSteps(_fullHome),
      overdue: [
        _task(
          't-gutters',
          'Clean gutters & downspouts',
          DateTime(2026, 9, 28),
          minutes: 45,
          description: gutterConsequence,
          diyOrPro: 'diy',
          tools: const ['Ladder', 'Gloves'],
        ),
      ],
      upcoming: _upcoming(now),
      upcomingCount: 5,
      done: [
        HomeDoneTask(
          taskId: 'd1',
          name: 'Cleaned dryer vent',
          completedDate: DateTime(2026, 10, 2),
        ),
        HomeDoneTask(
          taskId: 'd2',
          name: 'Tested GFCI outlets',
          completedDate: DateTime(2026, 10, 1),
        ),
        HomeDoneTask(
          taskId: 'd3',
          name: 'Re-caulked tub',
          completedDate: DateTime(2026, 9, 30),
        ),
        HomeDoneTask(
          taskId: 'd4',
          name: 'Cleaned fridge coils',
          completedDate: DateTime(2026, 9, 28),
        ),
      ],
      doneCount: 4,
      insights: _kitInsights,
      moreLabel: 'Insurance renews in 9 days',
      lastAppOpen: DateTime(2026, 10, 3),
    );
  }

  /// Offline: the healthy screen from the cache (kit 2.29).
  static HomeSnapshot offline() => healthy().copyWith(
    online: false,
    lastSynced: DateTime(2026, 10, 4, 14, 14),
  );

  /// Score 61 with three overdue tasks (kit 2.26).
  static HomeSnapshot needsAttention() {
    final now = DateTime(2026, 10, 12, 9);
    return healthy().copyWith(
      now: now,
      score: const HomeScore(
        composite: 61,
        maint: 48,
        docs: 91,
        emerg: 80,
        trendDelta: -9,
        propertyAgeDays: 410,
        withheld: false,
      ),
      overdue: [
        _task(
          't-gutters',
          'Clean gutters & downspouts',
          DateTime(2026, 10, 6),
          minutes: 45,
          description: gutterConsequence,
          diyOrPro: 'diy',
        ),
        _task(
          't-filter',
          'Replace HVAC air filter',
          DateTime(2026, 10, 8),
          minutes: 15,
          cost: 25,
          item: 'Furnace',
        ),
        _task(
          't-smoke',
          'Test smoke & CO detectors',
          DateTime(2026, 10, 10),
          minutes: 10,
          category: 'Safety',
        ),
      ],
      upcoming: _upcoming(now),
      upcomingCount: 4,
      done: [
        HomeDoneTask(
          taskId: 'd1',
          name: 'Cleaned dryer vent',
          completedDate: DateTime(2026, 10, 2),
        ),
        HomeDoneTask(
          taskId: 'd2',
          name: 'Tested GFCI outlets',
          completedDate: DateTime(2026, 10, 1),
        ),
      ],
      doneCount: 2,
      banners: const [insuranceTomorrow],
      moreLabel: null,
    );
  }

  /// Score 34 with eight overdue tasks (kit 2.27).
  static HomeSnapshot atRisk() {
    final now = DateTime(2026, 11, 16, 9);
    final overdue = <HomeTask>[
      _task(
        't-gutters',
        'Clean gutters & downspouts',
        DateTime(2026, 10, 6),
        minutes: 45,
        description:
            'Leaves are piling up and fall rain is coming. Overflow is starting to stain the fascia.',
        diyOrPro: 'diy',
      ),
      _task(
        't-filter',
        'Replace HVAC air filter',
        DateTime(2026, 10, 8),
        minutes: 15,
        cost: 25,
        item: 'Furnace',
      ),
      _task(
        't-smoke',
        'Test smoke & CO detectors',
        DateTime(2026, 10, 10),
        minutes: 10,
        category: 'Safety',
      ),
      _task('t-gfci', 'Test GFCI outlets', DateTime(2026, 10, 14), minutes: 10),
      _task('t-dryer', 'Clean dryer vent', DateTime(2026, 10, 20), minutes: 30),
      _task(
        't-coils',
        'Clean fridge coils',
        DateTime(2026, 10, 25),
        minutes: 20,
      ),
      _task('t-caulk', 'Re-caulk tub', DateTime(2026, 11, 1), minutes: 60),
      _task(
        't-extinguisher',
        'Check the fire extinguisher gauge',
        DateTime(2026, 11, 8),
        minutes: 2,
      ),
    ];
    return healthy().copyWith(
      now: now,
      score: const HomeScore(
        composite: 34,
        maint: 18,
        docs: 52,
        emerg: 40,
        trendDelta: -27,
        propertyAgeDays: 450,
        withheld: false,
      ),
      overdue: overdue,
      upcoming: _upcoming(now),
      upcomingCount: 3,
      done: const [],
      doneCount: 0,
      insights: [
        ..._kitInsights,
        const HomeInsight(
          id: 'emergency',
          kind: HomeInsightKind.emergency,
          eyebrow: 'EMERGENCY INFO',
          title: '2 of 3 shutoffs missing',
          detail: 'Know where they are before you need them',
        ),
      ],
      counts: _fullHome.copyWith(shutoffsComplete: const ['water']),
      banners: const [insuranceExpired, emergencyInfo],
      moreLabel: null,
      lastAppOpen: DateTime(2026, 11, 15),
    );
  }

  /// Back after 69 days, score 64 (kit 2.28).
  static HomeSnapshot returning() {
    final now = DateTime(2026, 12, 12, 9);
    final lastOpen = DateTime(2026, 10, 4);
    final overdue = <HomeTask>[
      _task(
        't-gutters',
        'Clean gutters & downspouts',
        DateTime(2026, 11, 1),
        minutes: 45,
      ),
      _task(
        't-filter',
        'Replace HVAC air filter',
        DateTime(2026, 11, 7),
        minutes: 15,
      ),
      _task('t-faucets', 'Drain the outdoor faucets', DateTime(2026, 11, 15)),
    ];
    return healthy().copyWith(
      now: now,
      score: const HomeScore(
        composite: 64,
        maint: 41,
        docs: 91,
        emerg: 80,
        trendDelta: -18,
        propertyAgeDays: 500,
        withheld: false,
      ),
      overdue: overdue,
      upcoming: [
        _task(
          't-smoke',
          'Test smoke & CO detectors',
          DateTime(2026, 12, 14),
          minutes: 10,
        ),
        _task(
          't-ext',
          'Check the fire extinguisher gauge',
          DateTime(2026, 12, 20),
          minutes: 2,
        ),
        _task(
          't-vents',
          'Vacuum return vents',
          DateTime(2027, 1, 15),
          minutes: 20,
        ),
      ],
      upcomingCount: 3,
      doneCount: 6,
      insights: _kitInsights.take(2).toList(),
      banners: const [freezeTonight],
      moreLabel: null,
      lastAppOpen: lastOpen,
      away: [
        AwayItem(
          id: 't-gutters',
          kind: AwayKind.task,
          tone: AwayTone.urgent,
          title: 'Clean gutters & downspouts',
          detail: 'CAME DUE NOV 1 · 45 MIN',
          trailing: '41 DAYS',
          occurredOn: DateTime(2026, 11, 1),
        ),
        AwayItem(
          id: 't-filter',
          kind: AwayKind.task,
          tone: AwayTone.urgent,
          title: 'Replace HVAC air filter',
          detail: 'CAME DUE NOV 7 · 15 MIN',
          trailing: '35 DAYS',
          occurredOn: DateTime(2026, 11, 7),
        ),
        AwayItem(
          id: 't-faucets',
          kind: AwayKind.task,
          tone: AwayTone.urgent,
          title: 'Drain the outdoor faucets',
          detail: 'CAME DUE NOV 15',
          trailing: '27 DAYS',
          occurredOn: DateTime(2026, 11, 15),
        ),
        AwayItem(
          id: 'w-washer',
          kind: AwayKind.warranty,
          tone: AwayTone.ended,
          title: 'Washer warranty ended',
          detail: 'DEC 9 · HALDEN · NOTHING TO DO',
          trailing: 'ENDED',
          occurredOn: DateTime(2026, 12, 9),
        ),
        AwayItem(
          id: 'p-bath',
          kind: AwayKind.project,
          tone: AwayTone.done,
          title: 'Bath renovation finished',
          detail: 'NOV 6 · \$14,120 OF \$14,500 · ON BUDGET',
          trailing: 'DONE',
          occurredOn: DateTime(2026, 11, 6),
        ),
      ],
    );
  }

  /// Every state's fixture by name, for loops.
  static Map<String, HomeSnapshot> all() => {
    'emptyPlain': emptyPlain(),
    'midSetup': midSetup(),
    'sparse': sparse(),
    'healthy': healthy(),
    'needsAttention': needsAttention(),
    'atRisk': atRisk(),
    'returning': returning(),
    'offline': offline(),
  };
}
