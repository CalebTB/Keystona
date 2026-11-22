import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/projects/presenters/project_form_values.dart';
import 'package:keystona/features/projects/widgets/project_form_phases.dart';

double _opacity(WidgetTester t, String name) => t
    .widget<Opacity>(
      find.ancestor(of: find.text(name), matching: find.byType(Opacity)).first,
    )
    .opacity;

void main() {
  testWidgets('D6: phases drop in one after another, 140 ms apart', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProjectFormPhases(
              rows: [
                FormPhaseRow(1, 'Demo', ''),
                FormPhaseRow(2, 'Rough-in', ''),
              ],
              help: 'help',
            ),
          ),
        ),
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 150));
    expect(_opacity(t, 'Demo'), greaterThan(_opacity(t, 'Rough-in')));
    await t.pumpAndSettle();
    expect(_opacity(t, 'Rough-in'), 1);
  });
}
