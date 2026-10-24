import 'package:flutter/painting.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../models/project_budget_summary.dart';

/// Colors of a [BudgetTone]. Words always accompany the color.
abstract final class BudgetPalette {
  /// Bar / line fill.
  static Color fill(BudgetTone tone) => switch (tone) {
        BudgetTone.onTrack => AuroraColors.cobalt,
        BudgetTone.watch => AuroraColors.amber,
        BudgetTone.over => AuroraColors.coral,
        BudgetTone.saved => AuroraColors.olive,
        BudgetTone.none => AuroraColors.inkCheckBorder,
      };

  /// Text on white.
  static Color text(BudgetTone tone) => switch (tone) {
        BudgetTone.onTrack => AuroraColors.ink,
        BudgetTone.watch => AuroraColors.amberDeep,
        BudgetTone.over => AuroraColors.coralDeep,
        BudgetTone.saved => AuroraColors.olive,
        BudgetTone.none => AuroraColors.inkSecondary,
      };

  /// Outline of a pill.
  static Color outline(BudgetTone tone) => switch (tone) {
        BudgetTone.onTrack => AuroraColors.cobalt,
        BudgetTone.watch => AuroraColors.amber,
        BudgetTone.over => AuroraColors.coral,
        BudgetTone.saved => AuroraColors.olive,
        BudgetTone.none => AuroraColors.inkInputBorder,
      };

  /// Pill text.
  static Color pillText(BudgetTone tone) => switch (tone) {
        BudgetTone.onTrack => AuroraColors.cobalt,
        BudgetTone.watch => AuroraColors.amberDeep,
        BudgetTone.over => AuroraColors.coralDeep,
        BudgetTone.saved => AuroraColors.olive,
        BudgetTone.none => AuroraColors.inkSecondary,
      };
}
