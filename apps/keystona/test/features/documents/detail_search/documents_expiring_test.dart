import 'dart:async';
import 'dart:ui' show AccessibilityFeatures;

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:keystona/features/documents/widgets/expiring/expiry_countdown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_glide_group.dart';
import 'package:keystona/core/widgets/aurora/aurora_pressable.dart';
import 'package:keystona/core/widgets/empty_state.dart';
import 'package:keystona/core/widgets/error_view.dart';
import 'package:keystona/features/documents/providers/document_repositories_provider.dart';
import 'package:keystona/features/documents/models/expiring_groups.dart';
import 'package:keystona/features/documents/screens/documents_expiring_screen.dart';
import 'package:keystona/features/documents/widgets/expiring/expiring_range_tabs.dart';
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

  group('range tabs', () {
    final tabs = find.byType(ExpiringRangeTabs);
    final glide = find.byType(AuroraGlideGroup<ExpiringRange>);

    testWidgets('the pills are short, the touch target is not', (tester) async {
      final option = find
          .descendant(of: tabs, matching: find.byType(AuroraPressable))
          .first;
      await _open(tester, _repo());
      await tester.pump();

      // Was 38 high inside a 3 pt frame (46 in all).
      final pill = tester.getSize(option);
      expect(pill.height, lessThan(36));
      expect(tester.getSize(glide).height, lessThan(46 - 6));
      expect(tester.getSize(tabs).height, greaterThanOrEqualTo(44));

      // Position: the control spans the content width, options in order.
      final left = tester.getCenter(find.text('30 days')).dx;
      final mid = tester.getCenter(find.text('90 days')).dx;
      final right = tester.getCenter(find.text('All')).dx;
      expect(left < mid && mid < right, isTrue);
      expect(tester.getRect(tabs).left, lessThan(left));
      expect(tester.getRect(tabs).right, greaterThan(right));

      // A tap just above the pill, inside the 44 pt box, still picks it.
      final pillRect = tester.getRect(option);
      final inset = (44 - pillRect.height) / 2 - 1;
      await tester.tapAt(Offset(pillRect.center.dx, pillRect.top - inset));
      await tester.pumpAndSettle();
      expect(find.text('NEXT 90 DAYS').hitTestable(), findsNothing);
    });

    testWidgets('the ink pill glides to the tapped option', (tester) async {
      await _open(tester, _repo());
      await tester.pump();
      final from = tester.getCenter(find.text('90 days')).dx;
      final to = tester.getCenter(find.text('30 days')).dx;

      await tester.tap(find.text('30 days'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final mid = debugGlidePills(tester.renderObject(glide));
      expect(mid, hasLength(1));
      final x = tester.getTopLeft(glide).dx + mid.single.center.dx;
      expect(x, lessThan(from));
      expect(x, greaterThan(to));

      await tester.pumpAndSettle();
      final end = debugGlidePills(tester.renderObject(glide));
      expect(
        tester.getTopLeft(glide).dx + end.single.center.dx,
        closeTo(to, 1),
      );
    });
  });

  group('a range with nothing in it', () {
    const line = 'Nothing ends in the next 90 days.';

    FakeExpiringRepository later() => FakeExpiringRepository([
      expiring('a', 'Termite bond', 200),
      expiring('b', 'Roof warranty', 220),
    ]);

    testWidgets('the footer glides instead of jumping', (tester) async {
      await _open(tester, later());
      await tester.pumpAndSettle();
      final footer = find.textContaining('WE REMIND YOU');
      final before = _top(tester, footer);
      expect(find.text(line), findsOneWidget);

      await tester.tap(find.text('All'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final mid = _top(tester, footer);
      // Still fading out: the line is painted, nothing overlaps yet.
      expect(find.text(line), findsOneWidget);
      await tester.pumpAndSettle();
      final after = _top(tester, footer);
      expect(find.text(line), findsNothing);
      expect(after, isNot(closeTo(before, 1)));
      expect(mid, isNot(closeTo(before, 0.01)));
      expect(mid, isNot(closeTo(after, 0.01)));

      // And back: the line returns, the footer moves back up smoothly.
      await tester.tap(find.text('90 days'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final back = _top(tester, footer);
      expect(back, isNot(closeTo(after, 0.01)));
      expect(back, isNot(closeTo(before, 0.01)));
      await tester.pumpAndSettle();
      expect(find.text(line), findsOneWidget);
      expect(_top(tester, footer), closeTo(before, 1));
    });

    testWidgets('Reduce Motion: the space switches at once', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const _Reduce();
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _open(tester, later());
      await tester.pumpAndSettle();
      final footer = find.textContaining('WE REMIND YOU');
      final before = _top(tester, footer);

      await tester.tap(find.text('All'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      // Rows are in their slots at once; the line only crossfades.
      expect(_top(tester, footer), greaterThan(before));
      await tester.pumpAndSettle();
      expect(find.text(line), findsNothing);
    });
  });
}

class _Reduce implements AccessibilityFeatures {
  const _Reduce();

  @override
  bool get disableAnimations => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => false;
}
