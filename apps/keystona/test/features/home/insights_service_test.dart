import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/services/insights_service.dart';

void main() {
  test('nothing to say gives no cards', () {
    expect(InsightsService.build(const InsightInputs()), isEmpty);
  });

  test('INS-001 lifespan over 80 percent, kit copy', () {
    final cards = InsightsService.build(
      const InsightInputs(
        lifespan: [
          LifespanInsightItem(
            id: 'wh',
            name: 'Water heater',
            ageYears: 13,
            lifeYears: 15,
          ),
          LifespanInsightItem(
            id: 'new',
            name: 'Roof',
            ageYears: 2,
            lifeYears: 25,
          ),
        ],
      ),
    );
    expect(cards, hasLength(1));
    expect(cards.single.eyebrow, 'DUE SOON');
    expect(cards.single.title, 'Water heater nearing end of life');
    expect(cards.single.detail, '13 of 15 years · start pricing');
    expect(cards.single.refId, 'wh');
  });

  test(
    'INS-001 exactly 80 percent is not enough; past life reads differently',
    () {
      expect(
        InsightsService.build(
          const InsightInputs(
            lifespan: [
              LifespanInsightItem(
                id: 'a',
                name: 'A',
                ageYears: 8,
                lifeYears: 10,
              ),
            ],
          ),
        ),
        isEmpty,
      );
      final past = InsightsService.build(
        const InsightInputs(
          lifespan: [
            LifespanInsightItem(
              id: 'a',
              name: 'Furnace',
              ageYears: 20,
              lifeYears: 18,
            ),
          ],
        ),
      ).single;
      expect(past.eyebrow, 'PAST EXPECTED LIFE');
      expect(past.title, 'Furnace past its expected life');
    },
  );

  test('INS-001 shows the worst two', () {
    final cards = InsightsService.build(
      const InsightInputs(
        lifespan: [
          LifespanInsightItem(id: 'a', name: 'A', ageYears: 9, lifeYears: 10),
          LifespanInsightItem(id: 'b', name: 'B', ageYears: 10, lifeYears: 10),
          LifespanInsightItem(id: 'c', name: 'C', ageYears: 85, lifeYears: 100),
        ],
      ),
    );
    expect([for (final c in cards) c.refId], ['b', 'a']);
  });

  test('INS-002 documents expiring', () {
    expect(
      InsightsService.build(
        const InsightInputs(expiringDocuments: 1),
      ).single.title,
      '1 document expiring soon',
    );
    expect(
      InsightsService.build(
        const InsightInputs(expiringDocuments: 3),
      ).single.title,
      '3 documents expiring soon',
    );
  });

  test('INS-003 seasonal, kit copy, hidden when finished', () {
    final card = InsightsService.build(
      const InsightInputs(seasonName: 'fall', seasonDone: 3, seasonTotal: 7),
    ).single;
    expect(card.eyebrow, 'SEASONAL · 3 OF 7');
    expect(card.title, 'Fall prep checklist');
    expect(card.detail, 'Winterize before the first freeze');
    expect(
      InsightsService.build(
        const InsightInputs(seasonName: 'fall', seasonDone: 7, seasonTotal: 7),
      ),
      isEmpty,
    );
  });

  test('INS-004 emergency under 50, kit copy', () {
    final card = InsightsService.build(
      const InsightInputs(emergScore: 20, shutoffsComplete: ['water']),
    ).single;
    expect(card.eyebrow, 'EMERGENCY INFO');
    expect(card.title, '2 of 3 shutoffs missing');
    expect(card.detail, 'Know where they are before you need them');
    expect(InsightsService.build(const InsightInputs(emergScore: 50)), isEmpty);
    expect(
      InsightsService.build(
        const InsightInputs(
          emergScore: 40,
          shutoffsComplete: ['water', 'gas', 'electrical'],
        ),
      ).single.title,
      'Emergency info incomplete',
    );
  });

  test('INS-005 paused only for a home with tasks and 30+ days of age', () {
    const paused = InsightInputs(
      hasTasks: true,
      propertyAgeDays: 90,
      daysSinceLastCompletion: 31,
    );
    expect(InsightsService.build(paused).single.kind, HomeInsightKind.paused);
    expect(
      InsightsService.build(
        const InsightInputs(
          hasTasks: true,
          propertyAgeDays: 90,
          daysSinceLastCompletion: 29,
        ),
      ),
      isEmpty,
    );
    expect(
      InsightsService.build(
        const InsightInputs(
          hasTasks: true,
          propertyAgeDays: 10,
          daysSinceLastCompletion: null,
        ),
      ),
      isEmpty,
    );
    expect(
      InsightsService.build(
        const InsightInputs(
          hasTasks: true,
          propertyAgeDays: 90,
          daysSinceLastCompletion: null,
        ),
      ).single.kind,
      HomeInsightKind.paused,
    );
  });

  test('INS-006 warranty within 90 days, kit copy', () {
    final card = InsightsService.build(
      const InsightInputs(
        warranties: [
          WarrantyInsightItem(id: 'dw', name: 'Dishwasher', daysLeft: 45),
          WarrantyInsightItem(id: 'far', name: 'Roof', daysLeft: 91),
          WarrantyInsightItem(id: 'gone', name: 'Old', daysLeft: -1),
        ],
      ),
    ).single;
    expect(card.eyebrow, 'IN 45 DAYS');
    expect(card.title, 'Dishwasher warranty ending');
    expect(card.detail, 'Book a checkup while covered');
  });

  test('INS-007 celebration at 3 tasks in a week', () {
    expect(
      InsightsService.build(const InsightInputs(doneThisWeek: 2)),
      isEmpty,
    );
    expect(
      InsightsService.build(const InsightInputs(doneThisWeek: 4)).single.title,
      'Great week — 4 tasks done!',
    );
  });

  test('order follows the spec priority and is capped at five', () {
    final cards = InsightsService.build(
      const InsightInputs(
        lifespan: [
          LifespanInsightItem(
            id: 'wh',
            name: 'Water heater',
            ageYears: 13,
            lifeYears: 15,
          ),
        ],
        expiringDocuments: 2,
        seasonName: 'fall',
        seasonDone: 1,
        seasonTotal: 4,
        emergScore: 10,
        hasTasks: true,
        propertyAgeDays: 99,
        daysSinceLastCompletion: 40,
        warranties: [
          WarrantyInsightItem(id: 'dw', name: 'Dishwasher', daysLeft: 10),
        ],
        doneThisWeek: 5,
      ),
    );
    expect(cards, hasLength(InsightsService.maxCards));
    expect(
      [for (final c in cards) c.kind],
      [
        HomeInsightKind.lifespan,
        HomeInsightKind.documents,
        HomeInsightKind.seasonal,
        HomeInsightKind.emergency,
        HomeInsightKind.paused,
      ],
    );
  });

  test('the celebration is dropped first when there is no room', () {
    final cards = InsightsService.build(
      const InsightInputs(
        lifespan: [
          LifespanInsightItem(id: 'a', name: 'A', ageYears: 9, lifeYears: 10),
          LifespanInsightItem(id: 'b', name: 'B', ageYears: 10, lifeYears: 10),
        ],
        expiringDocuments: 1,
        emergScore: 10,
        warranties: [
          WarrantyInsightItem(id: 'dw', name: 'Dishwasher', daysLeft: 10),
        ],
        doneThisWeek: 5,
      ),
    );
    expect(
      cards.map((c) => c.kind),
      isNot(contains(HomeInsightKind.celebration)),
    );
  });
}
