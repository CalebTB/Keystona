import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_c.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../services/export_formatters.dart';
import '../../settings_copy.dart';

/// "Your data is always yours": the free copy-of-everything request, on any
/// plan. The button becomes the status line once a copy is asked for.
class YourDataCard extends StatelessWidget {
  const YourDataCard({
    super.key,
    required this.line,
    required this.weekday,
    required this.busy,
    required this.onRequest,
  });

  final ExportRequestLine line;

  /// The day the email is due, for [ExportRequestLine.requested].
  final String weekday;

  /// A request is going out; the button waits.
  final bool busy;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: a.of(AuroraSpacing.space7),
        vertical: a.of(AuroraSpacing.space6),
      ),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: a.of(AuroraSpacing.space4),
        children: [
          Row(
            spacing: a.of(AuroraSpacing.space3),
            children: [
              Icon(
                CupertinoIcons.shield,
                size: a.of(AuroraSettingsCSizes.shieldGlyph),
                color: AuroraColors.olive,
              ),
              Expanded(
                child: Text(SettingsCopy.exportYours, style: AuroraType.h3),
              ),
            ],
          ),
          Text(
            SettingsDataCopy.exportYoursBody,
            style: AuroraType.bodyLg.copyWith(color: AuroraColors.inkBody),
          ),
          if (line == ExportRequestLine.ready)
            Text(
              SettingsDataCopy.exportReadyNoEmail,
              key: const ValueKey('export-ready-line'),
              style: AuroraType.bodyLg.copyWith(color: AuroraColors.olive),
            )
          else
            SecondaryButton(
              label: switch (line) {
                ExportRequestLine.requested => SettingsDataCopy.exportRequested(
                  weekday,
                ),
                ExportRequestLine.sent => SettingsDataCopy.exportSent,
                _ => SettingsCopy.exportRequest,
              },
              expand: true,
              onPressed: line == ExportRequestLine.none && !busy
                  ? onRequest
                  : null,
            ),
        ],
      ),
    );
  }
}
