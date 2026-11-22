import 'package:flutter/cupertino.dart';

import '../../../core/motion/launch/launch_frame.dart';
import '../../../core/motion/launch/launch_gate.dart';
import '../../../core/motion/arch/arch_painter.dart';
import '../../../core/motion/motion_flags.dart';
import '../../../core/theme/aurora_arch.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_dev.dart';
import '../../../core/theme/aurora_motion.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../core/widgets/aurora/aurora_toggle_row.dart';
import '../../documents/widgets/docs_tab/pulse_dot.dart';
import '../../home/widgets/overdue/completion_collapse.dart';
import '../../home/widgets/setup/setup_pulse_dot.dart';
import '../../subscription/widgets/premium/premium_unlocked_view.dart';

/// The animations rebuilt in P0, each live on this screen.
class MotionDemos extends StatelessWidget {
  const MotionDemos({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Wrap(
      spacing: a.of(AuroraSpacing.space5),
      runSpacing: a.of(AuroraSpacing.space5),
      children: const [
        _Tile(label: 'Press', child: _PressDemo()),
        _Tile(label: 'Press (circle)', child: _PressDemo(circle: true)),
        _Tile(label: 'Switch (C13)', child: _SwitchDemo()),
        _Tile(label: 'Pulse: Home, Docs', child: _PulseDemo()),
        _Tile(label: 'Chevron and expand', child: _ExpandDemo()),
        _Tile(label: 'Completion (C1 replaces)', child: _CompletionDemo()),
        _Tile(
          label: 'A1 first launch (tap to replay)',
          child: _LaunchDemo(LaunchKind.firstLaunch),
        ),
        _Tile(
          label: 'A2 every open (tap to replay)',
          child: _LaunchDemo(LaunchKind.everyDay),
        ),
        _Tile(
          label: 'D12 Premium unlocked (tap to replay)',
          child: _PremiumUnlockDemo(),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return SizedBox(
      width: a.of(AuroraDevSizes.demoTile) * 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: a.of(AuroraDevSizes.demoTileHeight),
            child: Align(alignment: Alignment.centerLeft, child: child),
          ),
          SizedBox(height: a.of(AuroraSpacing.space2)),
          Text(label, style: AuroraType.meta),
        ],
      ),
    );
  }
}

class _PressDemo extends StatelessWidget {
  const _PressDemo({this.circle = false});

  final bool circle;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final side = a.of(AuroraDevSizes.demoTileHeight);
    return AuroraPressable(
      onTap: () {},
      circle: circle,
      semanticLabel: circle ? 'Press circle demo' : 'Press demo',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AuroraColors.cobalt,
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle ? null : AuroraRadius.xl,
        ),
        child: SizedBox(
          width: circle ? side : a.of(AuroraDevSizes.demoTile),
          height: circle ? side : a.of(AuroraSizes.buttonHeight),
        ),
      ),
    );
  }
}

class _SwitchDemo extends StatefulWidget {
  const _SwitchDemo();

  @override
  State<_SwitchDemo> createState() => _SwitchDemoState();
}

class _SwitchDemoState extends State<_SwitchDemo> {
  bool _on = false;

  @override
  Widget build(BuildContext context) => AuroraSwitch(
    value: _on,
    onChanged: (v) => setState(() => _on = v),
    semanticLabel: 'Switch demo',
  );
}

class _PulseDemo extends StatelessWidget {
  const _PulseDemo();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SetupPulseDot(),
        SizedBox(width: a.of(AuroraSpacing.space9)),
        const PulseDot(),
      ],
    );
  }
}

class _ExpandDemo extends StatefulWidget {
  const _ExpandDemo();

  @override
  State<_ExpandDemo> createState() => _ExpandDemoState();
}

class _ExpandDemoState extends State<_ExpandDemo> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final motion = AuroraMotion.of(context);
    return AuroraPressable(
      onTap: () => setState(() => _open = !_open),
      semanticLabel: 'Expand demo',
      enforceTouchTarget: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedRotation(
            turns: _open ? 0.5 : 0,
            duration: motion.jump(AuroraMotion.standard),
            curve: AuroraMotion.out,
            child: Icon(
              CupertinoIcons.chevron_down,
              size: a.of(AuroraIconSizes.lg),
              color: AuroraColors.ink,
            ),
          ),
          AnimatedSize(
            duration: motion.jump(AuroraMotion.standard),
            curve: AuroraMotion.out,
            alignment: Alignment.topCenter,
            child: SizedBox(
              height: _open ? a.of(AuroraDevSizes.expandOpen) : 0,
              child: Text('Opened', style: AuroraType.meta),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletionDemo extends StatefulWidget {
  const _CompletionDemo();

  @override
  State<_CompletionDemo> createState() => _CompletionDemoState();
}

class _CompletionDemoState extends State<_CompletionDemo> {
  bool _completing = false;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return CompletionCollapse(
      completing: _completing,
      onCompleted: () {
        if (mounted) setState(() => _completing = false);
      },
      builder: (context, progress) => AuroraPressable(
        onTap: () => setState(() => _completing = true),
        semanticLabel: 'Completion demo',
        enforceTouchTarget: true,
        child: Transform.scale(
          scale: progress.active ? progress.check : 1,
          child: Icon(
            CupertinoIcons.check_mark_circled_solid,
            size: a.of(AuroraIconSizes.xl),
            color: AuroraColors.olive,
          ),
        ),
      ),
    );
  }
}

/// Plays A1 or A2 full screen over a paper page; the Reduce Motion switch on
/// this screen picks the Reduce Motion path.
class _LaunchDemo extends StatelessWidget {
  const _LaunchDemo(this.kind);

  final LaunchKind kind;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final side = a.of(AuroraDevSizes.demoTileHeight);
    return AuroraPressable(
      semanticLabel: 'Replay launch animation',
      onTap: () {
        final navigator = Navigator.of(context, rootNavigator: true);
        final reduce = !AuroraMotion.of(context).animates(MotionGroup.arch);
        navigator.push(
          PageRouteBuilder<void>(
            opaque: false,
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
            pageBuilder: (_, _, _) => LaunchPlayer(
              kind: kind,
              reduce: reduce,
              wordmark: 'Keystona',
              tagline: 'THE FULL RECORD OF YOUR HOME',
              onDone: navigator.pop,
            ),
          ),
        );
      },
      child: ArchMark(size: side, tone: ArchTone.paper),
    );
  }
}

/// Replays D12 (Premium unlocked) full screen. RevenueCat is not set up yet,
/// so this stands in for the server-confirmed flip that plays it for real.
class _PremiumUnlockDemo extends StatelessWidget {
  const _PremiumUnlockDemo();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      semanticLabel: 'Replay Premium unlocked',
      enforceTouchTarget: true,
      onTap: () {
        final navigator = Navigator.of(context, rootNavigator: true);
        navigator.push(
          CupertinoPageRoute<void>(
            builder: (_) => CupertinoPageScaffold(
              backgroundColor: AuroraColors.paper,
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: a.all(AuroraSpacing.space8),
                  child: PremiumUnlockedView(
                    expiresAt: DateTime.now().add(
                      AuroraMotionPremium.demoRenewIn,
                    ),
                    willRenew: true,
                    onManage: () {},
                    onClose: navigator.pop,
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: Icon(
        CupertinoIcons.lock_open,
        size: a.of(AuroraIconSizes.xl),
        color: AuroraColors.ink,
      ),
    );
  }
}
