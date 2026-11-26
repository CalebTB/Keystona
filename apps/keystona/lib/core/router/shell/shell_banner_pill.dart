import 'package:flutter/material.dart';

import '../../theme/aurora_colors.dart';
import '../../theme/aurora_motion.dart';
import '../../theme/aurora_scale.dart';
import '../../theme/aurora_typography.dart';

/// The floating banner of D5 (offline uploads) and D9 (offline queue): an ink
/// pill, lime once everything is synced. It slides up [AuroraMotionOffline.bannerRise]
/// and fades in (300 ms, `out`), swaps copy with a 100 ms crossfade, and
/// leaves in 250 ms (`inn`).
///
/// [text] null hides it. [hardCut] (Emergency, R6) and Reduce Motion skip the
/// motion: it appears and goes in one frame. It never takes taps.
class ShellBannerPill extends StatefulWidget {
  const ShellBannerPill({
    super.key,
    required this.text,
    this.done = false,
    this.hardCut = false,
  });

  final String? text;

  /// Lime "All synced" colors instead of ink.
  final bool done;
  final bool hardCut;

  @override
  State<ShellBannerPill> createState() => _ShellBannerPillState();
}

class _ShellBannerPillState extends State<ShellBannerPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  String _text = '';
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this);
    final t = widget.text;
    if (t != null) {
      _text = t;
      _done = widget.done;
      _c.value = 1;
    }
  }

  @override
  void didUpdateWidget(ShellBannerPill old) {
    super.didUpdateWidget(old);
    final animate = AuroraMotion.of(context).animates() && !widget.hardCut;
    final t = widget.text;
    if (t != null) {
      _text = t;
      _done = widget.done;
      if (animate) {
        _c.animateTo(
          1,
          duration: AuroraMotionOffline.bannerIn,
          curve: AuroraMotion.out,
        );
      } else {
        _c.value = 1;
      }
    } else if (animate) {
      _c.animateTo(
        0,
        duration: AuroraMotionOffline.bannerOut,
        curve: AuroraMotion.inn,
      );
    } else {
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final swap = AuroraMotion.of(context).animates() && !widget.hardCut
        ? AuroraMotionOffline.bannerSwap
        : Duration.zero;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        if (_c.value == 0) return const SizedBox(width: double.infinity);
        return IgnorePointer(
          child: Opacity(
            opacity: _c.value,
            child: Transform.translate(
              offset: Offset(
                0,
                (1 - _c.value) * a.of(AuroraMotionOffline.bannerRise),
              ),
              child: child,
            ),
          ),
        );
      },
      child: AnimatedContainer(
        key: const ValueKey('shell-banner'),
        duration: swap,
        height: a.of(AuroraMotionOffline.bannerHeight),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _done ? AuroraColors.lime : AuroraColors.ink,
          borderRadius: BorderRadius.circular(
            a.of(AuroraMotionOffline.bannerRadius),
          ),
        ),
        child: AnimatedSwitcher(
          duration: swap,
          child: Semantics(
            liveRegion: true,
            key: ValueKey(_text),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: a.of(AuroraMotionShell.bannerSide),
              ),
              child: Text(
                _text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuroraType.buttonSm.copyWith(
                  fontSize: a.of(AuroraMotionOffline.bannerFont),
                  fontWeight: FontWeight.w700,
                  color: _done ? AuroraColors.limeDeep : AuroraColors.paper,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
