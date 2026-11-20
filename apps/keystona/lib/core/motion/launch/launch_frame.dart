import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../../theme/aurora_arch.dart';
import '../../theme/aurora_motion.dart';
import '../arch/arch_geometry.dart';
import '../arch/arch_painter.dart';

/// Which launch animation plays.
enum LaunchKind {
  /// A1, once per install.
  firstLaunch,

  /// A2, every cold start after that.
  everyDay,
}

/// Everything one frame of A1 or A2 draws. Pure: [LaunchFrame.at] maps a
/// timestamp to a frame, so tests and goldens can sample any moment.
@immutable
class LaunchFrame {
  const LaunchFrame({
    required this.pose,
    this.coralOpacity = 1,
    this.archOpacity = 1,
    this.archScale = 1,
    this.homeScale = 1,
    this.grouped = false,
    this.wordmarkOpacity = 0,
    this.wordmarkRise = 0,
    this.taglineOpacity = 0,
    this.taglineRise = 0,
    this.ringScale = 0,
    this.ringOpacity = 0,
    this.ignorePointers = false,
  });

  final ArchPose pose;

  /// The coral cover over Home.
  final double coralOpacity;

  /// The arch and wordmark layer.
  final double archOpacity;

  /// Zoom of the arch around the opening.
  final double archScale;

  /// Zoom of the Home layer behind the cover.
  final double homeScale;

  /// The arch sits in the arch + wordmark + tagline group (centred as a
  /// column, board MoFirstLaunch) rather than alone at the screen centre
  /// (the launch screen's position).
  final bool grouped;

  final double wordmarkOpacity;

  /// Wordmark's remaining distance below its seat (px).
  final double wordmarkRise;

  final double taglineOpacity;

  /// Tagline's remaining distance below its seat (px).
  final double taglineRise;

  final double ringScale;
  final double ringOpacity;

  /// Taps reach Home from here on.
  final bool ignorePointers;

  /// Total time of the animation.
  static Duration totalFor(LaunchKind kind, {required bool reduce}) {
    if (reduce) {
      return kind == LaunchKind.firstLaunch
          ? AuroraMotionLaunch.reduceFirstLaunch
          : AuroraMotionLaunch.reduceEveryDay;
    }
    return kind == LaunchKind.firstLaunch
        ? AuroraMotionLaunch.firstLaunch
        : AuroraMotionLaunch.everyDay;
  }

  /// When the keystone locks (haptic), in ms; null on the Reduce Motion path.
  static double? lockMs(LaunchKind kind) => kind == LaunchKind.firstLaunch
      ? AuroraMotionLaunch.buildToReal(AuroraMotionLaunch.keystoneFall.end)
      : AuroraMotionLaunch.everyDayDrop.end;

  /// The launch screen's still frame: coral, arch, keystone lifted.
  static LaunchFrame get still => at(LaunchKind.everyDay, 0);

  static LaunchFrame at(LaunchKind kind, double ms, {bool reduce = false}) {
    if (reduce) return _reduced(kind, ms);
    return kind == LaunchKind.firstLaunch ? _firstLaunch(ms) : _everyDay(ms);
  }

  static LaunchFrame _reduced(LaunchKind kind, double ms) {
    if (kind == LaunchKind.everyDay) {
      final shown = AuroraMotionLaunch.reduceEveryDayIn.at(ms) *
          (1 - AuroraMotionLaunch.reduceEveryDayOut.at(ms));
      return LaunchFrame(
        pose: ArchPose.rest,
        coralOpacity: 1 - AuroraMotionLaunch.reduceEveryDayOut.at(ms),
        archOpacity: shown,
        ignorePointers: ms > AuroraMotionLaunch.reduceEveryDayOut.start,
      );
    }
    // The finished group fades in from the coral, holds and fades out.
    final fadeIn = AuroraMotionLaunch.reduceIn.at(ms);
    final out = 1 - AuroraMotionLaunch.reduceOut.at(ms);
    return LaunchFrame(
      pose: ArchPose.rest,
      grouped: true,
      coralOpacity: out,
      archOpacity: fadeIn * out,
      wordmarkOpacity: fadeIn * out,
      taglineOpacity: fadeIn * out,
      ignorePointers: AuroraMotionLaunch.reduceOut.at(ms) > 0,
    );
  }

  static LaunchFrame _everyDay(double ms) {
    final drop = AuroraMotionLaunch.everyDayDrop.at(ms, AuroraMotion.overshoot);
    final zoom = AuroraMotionLaunch.everyDayZoom.at(ms, AuroraMotionLaunch.zoomCurve);
    final homeIn = AuroraMotionLaunch.everyDayZoom.at(ms, AuroraMotion.out);
    return LaunchFrame(
      pose: ArchPose(
        stones: _keystoneOnly(
          StonePose(offset: Offset(0, -AuroraMotionLaunch.keystoneRaise * (1 - drop))),
        ),
      ),
      coralOpacity: 1 - AuroraMotionLaunch.everyDayCoralFade.at(ms),
      archOpacity: AuroraMotionLaunch.everyDayArchIn.at(ms, AuroraMotion.out) *
          (1 - AuroraMotionLaunch.everyDayArchFade.at(ms)),
      archScale: 1 + (AuroraMotionLaunch.zoomScale - 1) * zoom,
      homeScale:
          AuroraMotionLaunch.homeScaleFrom - (AuroraMotionLaunch.homeScaleFrom - 1) * homeIn,
      ignorePointers: ms >= AuroraMotionLaunch.everyDayZoom.start,
    );
  }

  static List<StonePose> _keystoneOnly(StonePose keystone) {
    final k = ArchGeometry.full.keystoneIndex;
    return [
      for (var i = 0; i < ArchGeometry.full.stoneCount; i++)
        i == k ? keystone : StonePose.rest,
    ];
  }

  static LaunchFrame _firstLaunch(double realMs) {
    final ms = realMs - AuroraMotionLaunch.introMs;
    // Pairs slide in and fade up.
    StonePose slide(LaunchSpan span, Offset from, {required bool left}) {
      final t = span.at(ms, AuroraMotionLaunch.stoneCurve);
      final o = left ? Offset(-from.dx, from.dy) : from;
      return StonePose(
        opacity: t.clamp(0.0, 1.0),
        offset: Offset(o.dx * (1 - t), o.dy * (1 - t)),
      );
    }

    final pier = AuroraMotionLaunch.piers.at(ms, AuroraMotion.out);
    final pierPose = StonePose(
      opacity: pier,
      scaleY: pier,
      origin: Alignment.bottomCenter,
    );

    // Keystone: appears high above, falls (ease in), bounces once.
    StonePose keystone;
    if (ms < AuroraMotionLaunch.keystoneAppearMs) {
      keystone = StonePose.hidden;
    } else {
      final fall = AuroraMotionLaunch.keystoneFall.at(
        ms,
        AuroraMotionLaunch.keystoneFallCurve,
      );
      var y = -AuroraMotionLaunch.keystoneHeight * (1 - fall);
      y -= AuroraMotionLaunch.keystoneBounce *
          AuroraMotionLaunch.keystoneUp.at(
            ms,
            AuroraMotionLaunch.keystoneUpCurve,
          ) *
          (1 -
              AuroraMotionLaunch.keystoneDown.at(
                ms,
                AuroraMotionLaunch.keystoneDownCurve,
              ));
      keystone = StonePose(
        opacity: AuroraMotionLaunch.keystoneAppear.at(ms),
        offset: Offset(0, y),
      );
    }

    final squash = AuroraMotionLaunch.settleIn.at(ms, AuroraMotion.out) *
        (1 - AuroraMotionLaunch.settleOut.at(ms, AuroraMotion.out));

    // Ring: .5 → .7 (fading in to .9), then out to 2.6 while it fades.
    double ringScale = 0;
    double ringOpacity = 0;
    if (ms >= AuroraMotionLaunch.ringIn.start &&
        ms < AuroraMotionLaunch.ringOut.end) {
      final a = AuroraMotionLaunch.ringIn.at(ms, AuroraMotionLaunch.easeOut);
      final b = AuroraMotionLaunch.ringOut.at(ms, AuroraMotionLaunch.easeOut);
      ringScale = AuroraMotionLaunch.ringScaleFrom +
          (AuroraMotionLaunch.ringScalePeak -
                  AuroraMotionLaunch.ringScaleFrom) *
              a +
          (AuroraMotionLaunch.ringScaleTo - AuroraMotionLaunch.ringScalePeak) *
              b;
      ringOpacity = AuroraMotionLaunch.ringOpacity * a * (1 - b);
    }

    final word = AuroraMotionLaunch.wordmark.at(ms, AuroraMotion.out);
    final tag = AuroraMotionLaunch.tagline.at(ms, AuroraMotion.out);
    final exit = 1 - AuroraMotionLaunch.firstLaunchExit.at(realMs);
    final stones = <StonePose>[
      slide(AuroraMotionLaunch.outerLeft, AuroraMotionLaunch.outerFrom, left: true),
      slide(AuroraMotionLaunch.innerLeft, AuroraMotionLaunch.innerFrom, left: true),
      keystone,
      slide(AuroraMotionLaunch.innerRight, AuroraMotionLaunch.innerFrom, left: false),
      slide(AuroraMotionLaunch.outerRight, AuroraMotionLaunch.outerFrom, left: false),
    ];
    return LaunchFrame(
      pose: ArchPose(
        stones: stones,
        leftPier: pierPose,
        rightPier: pierPose,
        whole: StonePose(
          scaleY: 1 - (1 - AuroraMotionLaunch.settleScaleY) * squash,
          origin: Alignment.bottomCenter,
        ),
      ),
      grouped: true,
      coralOpacity: exit,
      archOpacity: exit,
      wordmarkOpacity: word * exit,
      wordmarkRise: AuroraMotionLaunch.wordmarkRise * (1 - word),
      taglineOpacity: tag * exit,
      taglineRise: AuroraMotionLaunch.taglineRise * (1 - tag),
      ringScale: ringScale,
      ringOpacity: ringOpacity,
      ignorePointers: realMs >= AuroraMotionLaunch.firstLaunchExit.start,
    );
  }

  /// The arch tone on the coral cover.
  static const ArchTone tone = ArchTone.coral;
}
