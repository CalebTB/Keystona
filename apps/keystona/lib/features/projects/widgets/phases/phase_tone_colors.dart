import 'package:flutter/painting.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../phases_rules.dart';

/// Aurora colors of a [PhaseTone] (words always accompany the color).
extension PhaseToneColors on PhaseTone {
  /// Fill of a bar and stroke of a chip.
  Color get bar => switch (this) {
        PhaseTone.cobalt => AuroraColors.cobalt,
        PhaseTone.amber => AuroraColors.amber,
        PhaseTone.coral => AuroraColors.coral,
        PhaseTone.olive => AuroraColors.olive,
        PhaseTone.quiet => AuroraColors.inkBorderStrong,
      };

  /// Text beside the bar.
  Color get text => switch (this) {
        PhaseTone.cobalt => AuroraColors.inkBody,
        PhaseTone.amber => AuroraColors.amberDeep,
        PhaseTone.coral => AuroraColors.coralDeep,
        PhaseTone.olive => AuroraColors.olive,
        PhaseTone.quiet => AuroraColors.inkSecondary,
      };
}
