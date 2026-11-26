import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:keystona/features/documents/widgets/expiring/expiry_countdown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/empty_state.dart';
import 'package:keystona/core/widgets/error_view.dart';
import 'package:keystona/features/documents/providers/document_repositories_provider.dart';
import 'package:keystona/features/documents/screens/documents_expiring_screen.dart';
import 'package:keystona/features/documents/widgets/expiring/expiring_skeleton.dart';

import '../../../support/responsive_harness.dart';
import 'detail_search_support.dart';

/// Days from today, held inside the current calendar year. A date in another
/// year prints its year ("JAN 3, 2027"), which is wider; keeping every fixture
/// in this year makes the layout tests independent of the day they run on.
int _inThisYear(int days) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final last = DateTime(now.year, 12, 31).difference(today).inDays;
  final first = DateTime(now.year, 1, 1).difference(today).inDays;
  return days.clamp(first, last);
}

FakeExpiringRepository _repo({Completer<void>? gate, bool sameYear = false}) {
  int d(int days) => sameYear ? _inThisYear(days) : days;
  return FakeExpiringRepository([
    expiring('bath', 'Bath renovation permit', d(32), category: 'Permit'),
    expiring(
      'ins',
      'Homeowners insurance policy',
      d(8),
      provider: 'Statewide Mutual',
    ),
    expiring('wash', 'Halden washer warranty', d(65), category: 'Warranty'),
    expiring('term', 'Termite bond', d(117), category: 'Contract'),
    expiring('old1', 'Calder water heater warranty', d(-400)),
    expiring('old2', 'Previous homeowners policy', d(-300)),
  ], gate: gate);
}

List<Override> _overrides(FakeExpiringRepository repo) => [
  expiringDocumentsRepositoryProvider.overrideWithValue(repo),
];

Future<void> _open(WidgetTester tester, FakeExpiringRepository repo) async {
  await openScreen(tester, const DocumentsExpiringScreen(), _overrides(repo));
  await tester.pump();
}

double _top(WidgetTester tester, Finder f) => tester.getTopLeft(f).dy;

void main() {
  group('responsive', () {
    testResponsive(
      'expiring list',
      () => const DocumentsExpiringScreen(),
      wrap: (app) => scopeWrap(_overrides(_repo(sameYear: true)), app),
    );

    testResponsive(
      'expiring skeleton',
      () => const DocumentsExpiringScreen(),
      wrap: (app) => scopeWrap(_overrides(_repo(gate: Completer<void>())), app),
    );

    testResponsive(
      'expiring empty',
      () => const DocumentsExpiringScreen(),
      wrap: (app) => scopeWrap(_overrides(FakeExpiringRepository([])), app),
    );
  });

  testWidgets('shows a skeleton on the first frame', (tester) async {
    await openScreen(
      tester,
      const DocumentsExpiringScreen(),
      _overrides(_repo(gate: Completer<void>())),
    );
    expect(find.byType(ExpiringSkeleton), findsOneWidget);
  });

  testWidgets(
    'groups by urgency, soonest first, with the count in the header',
    (tester) async {
      await _open(tester, _repo());
      await tester.pump();

      expect(find.text('EVERYTHING WITH AN END DATE · 6'), findsOneWidget);
      expect(find.text('Expiring'), findsOneWidget);

      // Default range is 90 days: two bands, the 117-day bond is hidden.
      expect(find.text('NEXT 30 DAYS'), findsOneWidget);
      expect(find.text('NEXT 90 DAYS'), findsOneWidget);
      expect(find.text('LATER').hitTestable(), findsNothing);
      expect(find.text('Termite bond').hitTestable(), findsNothing);

      expect(
        _top(tester, find.text('NEXT 30 DAYS')) <
            _top(tester, find.text('NEXT 90 DAYS')),
        isTrue,
      );
      // Within the 90 band the earlier date comes first.
      expect(
        _top(tester, find.text('Bath renovation permit')) <
            _top(tester, find.text('Halden washer warranty')),
        isTrue,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is ExpiryCountdownChip && w.expiry.days == 8,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is ExpiryCountdownChip && w.expiry.days == 32,
        ),
        findsOneWidget,
      );
      expect(find.text('2 MONTHS'), findsOneWidget);
      expect(find.text('INSURANCE · STATEWIDE MUTUAL'), findsOneWidget);
    },
  );

  testWidgets('only the inside-30-days card offers Upload renewal', (
    tester,
  ) async {
    await _open(tester, _repo());
    await tester.pump();

    expect(find.text('Upload renewal'), findsOneWidget);
  });

  testWidgets('what already ended is set apart and muted', (tester) async {
    await _open(tester, _repo());
    await tester.pump();

    expect(find.text('ALREADY ENDED · 2'), findsOneWidget);
    expect(find.textContaining('KEPT FOR YOUR RECORD'), findsNWidgets(2));
    expect(
      _top(tester, find.text('ALREADY ENDED · 2')) >
          _top(tester, find.text('Halden washer warranty')),
      isTrue,
    );
  });

  testWidgets('30 days narrows the list and All adds Later', (tester) async {
    await _open(tester, _repo());
    await tester.pump();

    // Bands stay in the tree and slide (C9); a hidden one is not hit-testable.
    await tester.tap(find.text('30 days'));
    await tester.pumpAndSettle();
    expect(find.text('NEXT 30 DAYS').hitTestable(), findsOneWidget);
    expect(find.text('NEXT 90 DAYS').hitTestable(), findsNothing);
    expect(find.text('Halden washer warranty').hitTestable(), findsNothing);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.text('NEXT 90 DAYS').hitTestable(), findsOneWidget);
    expect(find.text('LATER').hitTestable(), findsOneWidget);
    expect(find.text('Termite bond').hitTestable(), findsOneWidget);
    expect(find.text('1 YEAR'), findsNothing);
  });

  testWidgets('a card opens the document', (tester) async {
    await _open(tester, _repo());
    await tester.pump();

    await tester.tap(find.text('Halden washer warranty'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('detail wash'), findsOneWidget);
  });

  testWidgets('a failed load shows retry, and retry loads', (tester) async {
    final repo = _repo()..failures = 1;
    await _open(tester, repo);
    await tester.pump();

    expect(find.byType(ErrorView), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();

    expect(find.byType(ErrorView), findsNothing);
    expect(find.text('NEXT 30 DAYS'), findsOneWidget);
  });

  testWidgets('nothing with an end date shows the empty state', (tester) async {
    await _open(tester, FakeExpiringRepository([]));
    await tester.pump();

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text('Nothing has an end date'), findsOneWidget);
  });

  testWidgets('a range with nothing in it says so', (tester) async {
    final repo = FakeExpiringRepository([expiring('t', 'Termite bond', 200)]);
    await _open(tester, repo);
    await tester.pump();

    expect(find.text('Nothing ends in the next 90 days.'), findsOneWidget);
    expect(find.text('Termite bond').hitTestable(), findsNothing);
  });

  testWidgets('keeps the footer about reminders', (tester) async {
    await _open(tester, _repo());
    await tester.pump();

    expect(
      find.text(
        'WE REMIND YOU 30 DAYS BEFORE EACH ONE · CHANGE IT IN SETTINGS',
      ),
      findsOneWidget,
    );
  });
}
