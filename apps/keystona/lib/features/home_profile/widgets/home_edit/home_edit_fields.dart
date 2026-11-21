import 'package:flutter/widgets.dart';

import '../../../../core/widgets/aurora/aurora_shake.dart';
import '../../edit/home_edit_form.dart';

/// The shake controllers and scroll keys for the fields of the HomeEdit form
/// that can be invalid (A6). Owned by the form's `State`; call [dispose] there.
class HomeEditFields {
  final Map<HomeEditField, AuroraShakeController> _shakes = {
    for (final f in HomeEditField.values) f: AuroraShakeController(),
  };
  final Map<HomeEditField, GlobalKey> _keys = {
    for (final f in HomeEditField.values) f: GlobalKey(),
  };

  /// Wraps [child] so [shake] can move it and [contextOf] can find it.
  Widget wrap(HomeEditField field, Widget child) =>
      AuroraShake(key: _keys[field], controller: _shakes[field]!, child: child);

  void shake(HomeEditField field) => _shakes[field]!.shake();

  BuildContext? contextOf(HomeEditField field) => _keys[field]!.currentContext;

  void dispose() {
    for (final c in _shakes.values) {
      c.dispose();
    }
  }
}

/// `fields?.wrap(...)` that falls back to [child] when there are no fields.
extension HomeEditFieldsWrap on HomeEditFields? {
  Widget wrapField(HomeEditField field, Widget child) =>
      this?.wrap(field, child) ?? child;
}
