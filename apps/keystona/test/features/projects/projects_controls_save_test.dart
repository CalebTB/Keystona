import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/core/widgets/aurora/aurora_glide_group.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/features/projects/photos_copy.dart';
import 'package:keystona/features/projects/screens/pair_maker_screen.dart';
import 'package:keystona/features/projects/widgets/photos/pair_maker_header.dart';
import 'package:keystona/features/projects/widgets/photos/photo_caption_sheet.dart';
import 'package:keystona/features/projects/widgets/photos/photo_segmented_control.dart';
import 'package:keystona/features/projects/widgets/project_segmented_control.dart';

import 'photos/photos_test_support.dart';

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(
    body: Center(child: SizedBox(width: 320, child: child)),
  ),
);

/// Taps the last label and checks the pill is between the two labels one
/// short step into the glide, then lands on the tapped one (C13).
Future<void> _expectGlide(WidgetTester t, String first, String last) async {
  final group = find.byType(AuroraGlideGroup<int>);
  final from = t.getCenter(find.text(first)).dx;
  final to = t.getCenter(find.text(last)).dx;
  await t.tap(find.text(last));
  await t.pump();
  await t.pump(const Duration(milliseconds: 100));
  final mid = debugGlidePills(t.renderObject(group));
  expect(mid, hasLength(1));
  final x = t.getTopLeft(group).dx + mid.single.center.dx;
  expect(x, greaterThan(from));
  expect(x, lessThan(to));
  await t.pumpAndSettle();
  final end = debugGlidePills(t.renderObject(group));
  expect(t.getTopLeft(group).dx + end.single.center.dx, closeTo(to, 1));
}

class _Seg extends StatefulWidget {
  const _Seg({required this.build});

  final Widget Function(int selected, ValueChanged<int> onChanged) build;

  @override
  State<_Seg> createState() => _SegState();
}

class _SegState extends State<_Seg> {
  int _i = 0;

  @override
  Widget build(BuildContext context) =>
      widget.build(_i, (v) => setState(() => _i = v));
}

void main() {
  testWidgets('project tabs: the ink pill glides to the tapped tab (C13)', (
    t,
  ) async {
    await t.pumpWidget(
      _host(
        _Seg(
          build: (s, on) => ProjectSegmentedControl(
            labels: const ['Phases', 'Budget', 'Photos'],
            selected: s,
            onChanged: on,
          ),
        ),
      ),
    );
    await _expectGlide(t, 'Phases', 'Photos');
  });

  testWidgets('photo views: the ink pill glides to the tapped view (C13)', (
    t,
  ) async {
    await t.pumpWidget(
      _host(
        _Seg(
          build: (s, on) => PhotoSegmentedControl(
            labels: const ['Slide', 'Fade'],
            selected: s,
            onChanged: on,
          ),
        ),
      ),
    );
    await _expectGlide(t, 'Slide', 'Fade');
  });

  testWidgets('Save pair plays the sequence before the screen closes', (
    t,
  ) async {
    final h = PhotosHarness(
      pairs: [kPair('pr1', 'a1', 'c2', name: 'Shower wall')],
    );
    await pumpPhotos(
      t,
      h,
      const PairMakerScreen(projectId: kPid, pairId: 'pr1'),
    );
    final save = find.descendant(
      of: find.byType(PairMakerHeader),
      matching: find.text(PhotosCopy.savePair),
    );
    await t.tap(save);
    // The write finished: "Saved" shows and the screen is still open.
    await t.pump(AuroraMotion.buttonSpinnerDelay);
    await t.pump(AuroraMotion.saveHold ~/ 2);
    expect(
      t.widget<SaveButton>(find.byType(SaveButton)).status,
      SaveStatus.saved,
    );
    expect(find.byType(PairMakerScreen), findsOneWidget);
    expect(find.text('home'), findsNothing);
    await t.pump(AuroraMotion.saveHold);
    await t.pumpAndSettle();
    expect(find.byType(PairMakerScreen), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('caption sheet: Saved plays before the sheet closes', (t) async {
    var written = '';
    String? result;
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await showPhotoCaptionSheet(
                context,
                initial: 'old',
                save: (text) async => written = text,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tap(find.byType(SaveButton));
    await t.pump();
    await t.pump(AuroraMotion.saveHold ~/ 2);
    expect(written, 'old');
    expect(
      t.widget<SaveButton>(find.byType(SaveButton)).status,
      SaveStatus.saved,
    );
    expect(result, isNull);
    await t.pump(AuroraMotion.saveHold);
    await t.pumpAndSettle();
    expect(find.byType(SaveButton), findsNothing);
    expect(result, 'old');
  });
}
