import 'package:flutter/painting.dart';

import '../../../core/theme/aurora_colors.dart';
import '../models/project_budget_summary.dart';
import '../services/project_status_service.dart';

/// Maps a status tone to Aurora colors. Words always accompany the color.
abstract final class ProjectTone {
  /// Text color on a white surface.
  static Color text(StatusTone tone) => switch (tone) {
        StatusTone.cobalt => AuroraColors.cobalt,
        StatusTone.amber => AuroraColors.amberDeep,
        StatusTone.coral => AuroraColors.coralDeep,
        StatusTone.lime => AuroraColors.olive,
        StatusTone.neutral => AuroraColors.inkSecondary,
      };

  /// Bar / outline color.
  static Color fill(StatusTone tone) => switch (tone) {
        StatusTone.cobalt => AuroraColors.cobalt,
        StatusTone.amber => AuroraColors.amber,
        StatusTone.coral => AuroraColors.coral,
        StatusTone.lime => AuroraColors.olive,
        StatusTone.neutral => AuroraColors.inkTrackOff,
      };

  static StatusTone ofBudget(BudgetTone tone) => switch (tone) {
        BudgetTone.onTrack => StatusTone.cobalt,
        BudgetTone.watch => StatusTone.amber,
        BudgetTone.over => StatusTone.coral,
        BudgetTone.saved => StatusTone.lime,
        BudgetTone.none => StatusTone.neutral,
      };
}
