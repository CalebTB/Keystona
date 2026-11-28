import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_motion.dart';
import '../../../../../core/theme/aurora_radius.dart';
import '../../../../../core/theme/aurora_projects_budget.dart';
import 'budget_receipt_fly.dart';

/// Wraps the budget overview and plays C2's flight: the receipt of a saved
/// expense shrinks from the sheet's thumbnail into the end of the bar
/// ([trackKey]) on the root overlay, 500 ms, and when it lands the hold ends,
/// so the bar grows and the total counts up.
///
/// [builder] gets `holding` true while the page must keep its old numbers.
/// The category page hosts too, with a [trackKey] that has no bar: it holds
/// its total until the sheet has closed, and the hold then ends at once. Reduce Motion, or no bar to land on: no flight, the hold ends at
/// once.
class BudgetReceiptFlyHost extends ConsumerStatefulWidget {
  const BudgetReceiptFlyHost({
    super.key,
    required this.projectId,
    required this.trackKey,
    required this.targetFraction,
    required this.builder,
  });

  final String projectId;

  /// Key on the bar's track.
  final GlobalKey trackKey;

  /// Where the fill ends after the new expense (0..1).
  final double? Function() targetFraction;

  final Widget Function(BuildContext context, bool holding) builder;

  /// The flying receipt; tests look for it.
  static const Key flightKey = ValueKey('budget-receipt-flight');

  @override
  ConsumerState<BudgetReceiptFlyHost> createState() =>
      _BudgetReceiptFlyHostState();
}

class _BudgetReceiptFlyHostState extends ConsumerState<BudgetReceiptFlyHost> {
  late final BudgetReceiptFly _fly = ref.read(budgetReceiptFlyProvider);
  OverlayEntry? _entry;

  @override
  void initState() {
    super.initState();
    _fly
      ..attach(widget.projectId)
      ..addListener(_onChange);
  }

  void _onChange() {
    if (!mounted) return;
    // A page covered by another budget page (the overview under a category)
    // only follows the hold; the page on top takes the flight.
    final covered = ModalRoute.of(context)?.isCurrent == false;
    final flight = covered ? null : _fly.takeFlight();
    if (flight != null) _start(flight);
    setState(() {});
  }

  void _start(BudgetReceiptFlight flight) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (flight.projectId != widget.projectId ||
        overlay == null ||
        !AuroraMotion.of(context).animates()) {
      _fly.release();
      return;
    }
    // The bar may have just been built (the first expense of a project).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final to = _target();
      if (to == null) {
        _fly.release();
        return;
      }
      _entry?.remove();
      final entry = OverlayEntry(
        builder: (_) => _FlyingReceipt(
          key: BudgetReceiptFlyHost.flightKey,
          flight: flight,
          to: to,
          onDone: () {
            _entry?.remove();
            _entry = null;
            if (mounted) _fly.release();
          },
        ),
      );
      _entry = entry;
      overlay.insert(entry);
    });
  }

  /// The end of the fill, a square as tall as the bar.
  Rect? _target() {
    final box = widget.trackKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final fraction = (widget.targetFraction() ?? 0)
        .clamp(0, AuroraBudgetSizes.barFull)
        .toDouble();
    final origin = box.localToGlobal(Offset.zero);
    final side = box.size.height;
    final end = Offset(origin.dx + box.size.width * fraction, origin.dy);
    return Rect.fromLTWH(end.dx - side, end.dy, side, side);
  }

  @override
  void dispose() {
    _fly
      ..removeListener(_onChange)
      ..detach(widget.projectId);
    _entry?.remove();
    _entry = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _fly.holds(widget.projectId));
}

/// The receipt in flight: shrinks and moves from [Flight.from] to [to], and
/// fades out as it lands.
class _FlyingReceipt extends StatefulWidget {
  const _FlyingReceipt({
    super.key,
    required this.flight,
    required this.to,
    required this.onDone,
  });

  final BudgetReceiptFlight flight;
  final Rect to;
  final VoidCallback onDone;

  @override
  State<_FlyingReceipt> createState() => _FlyingReceiptState();
}

class _FlyingReceiptState extends State<_FlyingReceipt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: AuroraMotionBudgetFly.duration,
    );
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    });
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          final t = AuroraMotion.inn.transform(_c.value);
          final rect = Rect.lerp(widget.flight.from, widget.to, t)!;
          final fade = ((1 - _c.value) / (1 - AuroraMotionBudgetFly.fadeFrom))
              .clamp(0.0, 1.0);
          return Stack(
            children: [
              Positioned.fromRect(
                rect: rect,
                child: Opacity(
                  opacity: fade,
                  child: ClipRRect(
                    borderRadius: AuroraRadius.tile,
                    child: Image(
                      image: ResizeImage(
                        FileImage(widget.flight.file),
                        width: AuroraMotionBudgetFly.snapshotCacheWidth,
                      ),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          const ColoredBox(color: AuroraColors.paper),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
