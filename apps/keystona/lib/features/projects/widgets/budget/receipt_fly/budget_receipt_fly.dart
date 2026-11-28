import 'dart:io';

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A receipt on its way to the budget bar (C2): the photo and where its
/// thumbnail was in the expense sheet when the save succeeded.
class BudgetReceiptFlight {
  const BudgetReceiptFlight({
    required this.projectId,
    required this.file,
    required this.from,
  });

  final String projectId;
  final File file;

  /// Global rect of the thumbnail in the sheet.
  final Rect from;
}

/// Coordinates the expense sheet and the budget overview for C2.
///
/// 1. The overview registers itself ([attach]); only then can a save [hold].
/// 2. Every save (and delete) calls [hold]: the overview keeps showing the old
///    total and bar while the sheet is still on screen, so the growth is not
///    played behind the scrim.
/// 3. Once the sheet has fully closed ([afterClosed]) a save with a receipt
///    calls [launch] with the thumbnail rect; the overview flies the receipt,
///    then [release]s the hold, so the bar grows as the receipt lands. A save
///    without a receipt just [release]s: the bar grows at once.
/// 4. A failed save, or a save whose receipt failed, calls [release] alone.
///
/// Without an attached overview (the category page, a sheet opened elsewhere)
/// [hold] returns false and nothing changes: the bar simply grows.
class BudgetReceiptFly extends ChangeNotifier {
  final Map<String, int> _hosts = {};
  String? _holding;
  BudgetReceiptFlight? _flight;

  void attach(String projectId) =>
      _hosts[projectId] = (_hosts[projectId] ?? 0) + 1;

  void detach(String projectId) {
    final left = (_hosts[projectId] ?? 1) - 1;
    if (left <= 0) {
      _hosts.remove(projectId);
      if (_holding == projectId) release();
    } else {
      _hosts[projectId] = left;
    }
  }

  /// True while the overview of [projectId] keeps its old numbers.
  bool holds(String projectId) => _holding == projectId;

  /// The pending flight, once.
  BudgetReceiptFlight? takeFlight() {
    final flight = _flight;
    _flight = null;
    return flight;
  }

  /// Asks the overview to hold its numbers; false when none is showing.
  bool hold(String projectId) {
    if (!_hosts.containsKey(projectId)) return false;
    _holding = projectId;
    notifyListeners();
    return true;
  }

  void launch(BudgetReceiptFlight flight) {
    if (_holding != flight.projectId) return;
    _flight = flight;
    notifyListeners();
  }

  void release() {
    if (_holding == null && _flight == null) return;
    _holding = null;
    _flight = null;
    notifyListeners();
  }
}

/// Runs [then] once the route behind [animation] (its `route.animation`) has
/// fully closed: now when it already has, or when there is none.
void afterClosed(Animation<double>? animation, VoidCallback then) {
  if (animation == null || animation.status == AnimationStatus.dismissed) {
    then();
    return;
  }
  late final AnimationStatusListener listener;
  listener = (status) {
    if (status != AnimationStatus.dismissed) return;
    animation.removeStatusListener(listener);
    then();
  };
  animation.addStatusListener(listener);
}

/// The one [BudgetReceiptFly]. It holds a flag and a rect, nothing per user,
/// and both are cleared by every exit path of a save.
final budgetReceiptFlyProvider = Provider<BudgetReceiptFly>((ref) {
  final fly = BudgetReceiptFly();
  ref.onDispose(fly.dispose);
  return fly;
});
