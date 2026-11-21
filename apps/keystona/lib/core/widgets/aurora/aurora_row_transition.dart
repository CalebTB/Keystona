import 'package:flutter/material.dart';

import '../../theme/aurora_motion.dart';
import 'aurora_flash.dart';

/// A row growing in (B4 insert, Undo restore): height 0 to full while the
/// opacity goes 0 to 1 (`out`). [animation] runs 0 to 1 over
/// `AuroraMotionRows.insert`. Under Reduce Motion it is a plain fade.
class AuroraRowEnter extends StatelessWidget {
  const AuroraRowEnter({
    super.key,
    required this.animation,
    required this.child,
  });

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!AuroraMotion.of(context).animates()) {
      return FadeTransition(opacity: animation, child: child);
    }
    final eased = animation.drive(CurveTween(curve: AuroraMotion.out));
    return ClipRect(
      child: SizeTransition(
        sizeFactor: eased,
        axisAlignment: -1,
        child: FadeTransition(opacity: eased, child: child),
      ),
    );
  }
}

/// B4 for lists that manage their own rows (a `ReorderableListView`): when
/// [active] is true on mount the row grows in ([AuroraRowEnter], 330 ms) and
/// then flashes lime (E4). When false it shows at rest. The new row is the
/// one that leads, so it is also scrolled into view.
class AuroraRowEnterOnce extends StatefulWidget {
  const AuroraRowEnterOnce({
    super.key,
    required this.active,
    required this.child,
    this.decoration,
    this.borderRadius,
  });

  final bool active;
  final Widget child;

  /// The row's own background and borders. The flash paints above it and
  /// below [child], so an opaque row background doesn't hide the lime.
  final Decoration? decoration;
  final BorderRadius? borderRadius;

  @override
  State<AuroraRowEnterOnce> createState() => _AuroraRowEnterOnceState();
}

class _AuroraRowEnterOnceState extends State<AuroraRowEnterOnce>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    value: widget.active ? 0 : 1,
  );

  @override
  void initState() {
    super.initState();
    if (!widget.active) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final motion = AuroraMotion.of(context);
      _c.duration = motion.animates()
          ? AuroraMotionRows.insert
          : AuroraMotion.fade;
      _c.forward();
      Scrollable.ensureVisible(
        context,
        duration: motion.jump(AuroraMotionRows.insert),
        curve: AuroraMotion.out,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = !AuroraMotion.of(context).animates();
    final flash = AuroraFlash(
      active: widget.active,
      borderRadius: widget.borderRadius,
      delay: reduced ? Duration.zero : AuroraMotionRows.insert,
      child: widget.child,
    );
    final decoration = widget.decoration;
    return AuroraRowEnter(
      animation: _c,
      child: decoration == null
          ? flash
          : DecoratedBox(decoration: decoration, child: flash),
    );
  }
}

/// A row leaving (B9 delete, list removal): it slides out to the left by its
/// full width while fading (`inn`), then its height collapses (standard
/// curve). [animation] runs 0 to 1 over `AuroraMotionRows.exit`; the slide
/// takes the first `exitSlideFraction`. Start it at that fraction for a row
/// that already slid out by hand. Under Reduce Motion it is a plain fade
/// (run it over `AuroraMotion.fade`).
class AuroraRowExit extends StatelessWidget {
  const AuroraRowExit({
    super.key,
    required this.animation,
    required this.child,
  });

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!AuroraMotion.of(context).animates()) {
      return FadeTransition(
        opacity: animation.drive(Tween<double>(begin: 1, end: 0)),
        child: child,
      );
    }
    const split = AuroraMotionRows.exitSlideFraction;
    final slide = animation.drive(
      CurveTween(curve: const Interval(0, split, curve: AuroraMotion.inn)),
    );
    final collapse = animation.drive(
      CurveTween(
        curve: const Interval(split, 1, curve: AuroraMotionRows.standard),
      ),
    );
    return ClipRect(
      child: SizeTransition(
        sizeFactor: collapse.drive(Tween<double>(begin: 1, end: 0)),
        axisAlignment: -1,
        child: FadeTransition(
          opacity: slide.drive(Tween<double>(begin: 1, end: 0)),
          child: SlideTransition(
            position: slide.drive(
              Tween<Offset>(begin: Offset.zero, end: const Offset(-1, 0)),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

enum _Phase { present, entering, exiting }

class _Entry<T> {
  _Entry(this.key, this.item, this.phase, TickerProvider vsync)
    : enter = AnimationController(vsync: vsync, value: 1),
      exit = AnimationController(vsync: vsync);

  final Object key;
  T item;
  _Phase phase;
  bool flash = false;
  final AnimationController enter;
  final AnimationController exit;

  void dispose() {
    enter.dispose();
    exit.dispose();
  }
}

/// A short, non-scrolling list of rows that animate in and out: a new key
/// inserts (330 ms, then the lime flash when it is [flashKey]), a missing key
/// leaves (slide out, then collapse). Rows live inside an existing scroll
/// view or card. The first build shows its rows without animating.
///
/// Rows are matched by [keyOf], so a row keeps its state while the list
/// changes. A key listed in [slidOutKeys] already slid out by hand (the swipe
/// to delete), so its exit starts at the collapse.
///
/// [divider] draws between rows (inside each row, so it enters and leaves
/// with it).
class AuroraAnimatedRows<T> extends StatefulWidget {
  const AuroraAnimatedRows({
    super.key,
    required this.items,
    required this.keyOf,
    required this.builder,
    this.flashKey,
    this.slidOutKeys = const <Object>{},
    this.divider,
    this.flashRadius,
  });

  final List<T> items;
  final Object Function(T item) keyOf;
  final Widget Function(BuildContext context, T item) builder;

  /// The row that flashes lime. A row flashes when this becomes its key, or
  /// when it is inserted while this is its key.
  final Object? flashKey;
  final Set<Object> slidOutKeys;
  final Widget? divider;
  final BorderRadius? flashRadius;

  @override
  State<AuroraAnimatedRows<T>> createState() => _AuroraAnimatedRowsState<T>();
}

class _AuroraAnimatedRowsState<T> extends State<AuroraAnimatedRows<T>>
    with TickerProviderStateMixin {
  late List<_Entry<T>> _entries;
  bool _animates = true;

  @override
  void initState() {
    super.initState();
    _entries = [
      for (final item in widget.items)
        _Entry<T>(widget.keyOf(item), item, _Phase.present, this),
    ];
    for (final e in _entries) {
      e.flash = e.key == widget.flashKey;
    }
  }

  @override
  void didUpdateWidget(AuroraAnimatedRows<T> old) {
    super.didUpdateWidget(old);
    final previous = {for (final e in _entries) e.key: e};
    final next = <_Entry<T>>[];
    final nextKeys = <Object>{};
    for (final item in widget.items) {
      final key = widget.keyOf(item);
      nextKeys.add(key);
      var entry = previous[key];
      var isNew = false;
      if (entry != null && entry.phase == _Phase.exiting) {
        // Came back while leaving (a rolled-back delete): start over.
        final stale = entry;
        WidgetsBinding.instance.addPostFrameCallback((_) => stale.dispose());
        entry = null;
      }
      if (entry == null) {
        isNew = true;
        entry = _Entry<T>(key, item, _Phase.entering, this);
        _startEnter(entry);
      } else {
        entry.item = item;
      }
      if (widget.flashKey == key && (isNew || old.flashKey != key)) {
        entry.flash = true;
      }
      next.add(entry);
    }
    for (var i = 0; i < _entries.length; i++) {
      final gone = _entries[i];
      if (nextKeys.contains(gone.key)) continue;
      if (gone.phase != _Phase.exiting && !_startExit(gone)) continue;
      next.insert(i.clamp(0, next.length), gone);
    }
    _entries = next;
  }

  void _startEnter(_Entry<T> e) {
    e.enter.duration = _animates ? AuroraMotionRows.insert : AuroraMotion.fade;
    e.enter.value = 0;
    e.enter.forward().then<void>((_) {
      if (mounted && e.phase == _Phase.entering) e.phase = _Phase.present;
    }, onError: (Object _) {});
  }

  /// Starts [e] leaving. False when it is already gone (Reduce Motion for a
  /// row that left by hand): drop it now.
  bool _startExit(_Entry<T> e) {
    final slid = widget.slidOutKeys.contains(e.key);
    if (!_animates && slid) {
      WidgetsBinding.instance.addPostFrameCallback((_) => e.dispose());
      return false;
    }
    e.phase = _Phase.exiting;
    e.exit.duration = _animates ? AuroraMotionRows.exit : AuroraMotion.fade;
    final from = _animates && slid ? AuroraMotionRows.exitSlideFraction : 0.0;
    e.exit.forward(from: from).then<void>((_) {
      if (mounted) _finishExit(e);
    }, onError: (Object _) {});
    return true;
  }

  void _finishExit(_Entry<T> e) {
    if (!mounted) return;
    setState(() => _entries.remove(e));
    // Disposed after the frame that stops building it.
    WidgetsBinding.instance.addPostFrameCallback((_) => e.dispose());
  }

  @override
  void dispose() {
    for (final e in _entries) {
      e.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _animates = AuroraMotion.of(context).animates();
    final enterReduced = !_animates;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _entries.length; i++)
          KeyedSubtree(
            key: ValueKey<Object>(_entries[i].key),
            child: AuroraRowExit(
              animation: _entries[i].exit,
              child: AuroraRowEnter(
                animation: _entries[i].enter,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (i > 0 && widget.divider != null) widget.divider!,
                    AuroraFlash(
                      active: _entries[i].flash,
                      borderRadius: widget.flashRadius,
                      delay: enterReduced
                          ? Duration.zero
                          : AuroraMotionRows.insert,
                      child: widget.builder(context, _entries[i].item),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
