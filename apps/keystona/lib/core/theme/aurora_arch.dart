import 'package:flutter/widgets.dart';

import 'aurora_colors.dart';

/// The Keystona arch: brand geometry and tones (board
/// `design/motion/Arch.dc.html`, construction in `ArchMaster.dc.html`).
///
/// Every value is in the arch's 100-unit view box. `ArchGeometry`
/// (`lib/core/motion/arch/arch_geometry.dart`) turns them into paths, and
/// `ArchPainter` scales them to the widget.
abstract final class AuroraArch {
  /// The square view box the paths are drawn in.
  static const double viewBox = 100;

  /// Outer ring radius (7 : 4 to the inner ring).
  static const double outerRadius = 42;

  /// Inner ring radius: the opening.
  static const double innerRadius = 24;

  /// Pier height below the springing line.
  static const double pierHeight = 14;

  /// Corner rounding, drawn as a round-joined stroke of this width (1.5 u
  /// corner radius).
  static const double round = 3;

  /// How far the keystone stands proud of the outer ring (+10%).
  static const double keystoneLift = 4;

  /// Gap between stones: real space, not a painted line.
  static const double gap = 3;

  /// The three-piece arch uses a slightly wider gap so it stays legible.
  static const double gapThreePiece = 3.4;

  /// Full arch.
  static const int stones = 5;

  /// Small arch for sizes under [threePieceBelow] (in-button loader, A4).
  static const int stonesThreePiece = 3;

  /// Below this edge length (logical px) switch to the three-piece arch.
  static const double threePieceBelow = 28;

  /// `asin` guard from the board (`Math.min(0.99, …)`).
  static const double asinLimit = 0.99;
}

/// A stone colour and a keystone colour, from the board's tones.
@immutable
class ArchTone {
  const ArchTone({required this.stone, required this.key, this.keyStroke});

  final Color stone;
  final Color key;

  /// The keystone's stroke when it differs from its fill (the refresh lock:
  /// lime fill, olive edge). Null paints the stroke in [key].
  final Color? keyStroke;

  /// Ink stones, coral keystone: on paper.
  static const ArchTone paper = ArchTone(
    stone: AuroraColors.ink,
    key: AuroraColors.coral,
  );

  /// White stones, ink keystone: on coral (launch, app-switcher cover).
  static const ArchTone coral = ArchTone(
    stone: AuroraColors.paper,
    key: AuroraColors.ink,
  );

  /// White stones, coral keystone: on ink.
  static const ArchTone ink = ArchTone(
    stone: AuroraColors.paper,
    key: AuroraColors.coral,
  );

  /// All white: inside a cobalt button (A4, A5 before the lock).
  static const ArchTone white = ArchTone(
    stone: AuroraColors.paper,
    key: AuroraColors.paper,
  );

  /// All olive: the saved arch on the lime wash (A5).
  static const ArchTone saved = ArchTone(
    stone: AuroraColors.olive,
    key: AuroraColors.olive,
  );

  ArchTone copyWith({Color? stone, Color? key, Color? keyStroke}) => ArchTone(
    stone: stone ?? this.stone,
    key: key ?? this.key,
    keyStroke: keyStroke ?? this.keyStroke,
  );

  @override
  bool operator ==(Object other) =>
      other is ArchTone &&
      other.stone == stone &&
      other.key == key &&
      other.keyStroke == keyStroke;

  @override
  int get hashCode => Object.hash(stone, key, keyStroke);
}
