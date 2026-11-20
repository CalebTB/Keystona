import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_c.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../settings_copy.dart';
import 'export_premium_pill.dart';
import '../../../../core/widgets/aurora/aurora_loader.dart';

/// Which "More exports" row is working.
enum MoreExport { documents, tasks }

/// The bordered "All documents" and "Tasks you've done" rows. Free users see
/// the Premium pill (a tap opens Premium); Premium users get a chevron.
class MoreExportsGroup extends StatelessWidget {
  const MoreExportsGroup({
    super.key,
    required this.isPremium,
    required this.documentsMeta,
    required this.tasksMeta,
    required this.onDocuments,
    required this.onTasks,
    this.busy,
  });

  final bool isPremium;
  final String documentsMeta;
  final String tasksMeta;
  final VoidCallback onDocuments;
  final VoidCallback onTasks;

  /// The row that is working; both rows ignore taps meanwhile.
  final MoreExport? busy;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Column(
        children: [
          _ExportRow(
            icon: CupertinoIcons.doc_text,
            title: SettingsDataCopy.exportAllDocs,
            meta: documentsMeta,
            locked: !isPremium,
            working: busy == MoreExport.documents,
            onTap: busy == null ? onDocuments : null,
          ),
          Container(
            height: AuroraBorders.hairline,
            color: AuroraColors.inkBorder,
          ),
          _ExportRow(
            icon: CupertinoIcons.calendar,
            title: SettingsDataCopy.exportTasks,
            meta: tasksMeta,
            locked: !isPremium,
            working: busy == MoreExport.tasks,
            onTap: busy == null ? onTasks : null,
          ),
        ],
      ),
    );
  }
}

class _ExportRow extends StatelessWidget {
  const _ExportRow({
    required this.icon,
    required this.title,
    required this.meta,
    required this.locked,
    required this.working,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String meta;
  final bool locked;
  final bool working;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final Widget trailing = locked
        ? const ExportPremiumPill()
        : working
        ? const AuroraLoader(size: AuroraSizes.spinner)
        : Icon(
            CupertinoIcons.chevron_right,
            size: a.of(AuroraIconSizes.sm),
            color: AuroraColors.inkSubtle,
          );
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: title,
      child: Opacity(
        opacity: locked ? AuroraSettingsCOpacity.locked : 1,
        child: Container(
          constraints: BoxConstraints(
            minHeight: a.minControl(AuroraSettingsCSizes.rowMinHeight),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: a.of(AuroraSpacing.space6),
            vertical: a.of(AuroraSpacing.space5),
          ),
          child: Row(
            spacing: a.of(AuroraSpacing.space5),
            children: [
              Container(
                width: a.of(AuroraSettingsCSizes.rowTile),
                height: a.of(AuroraSettingsCSizes.rowTile),
                decoration: BoxDecoration(
                  borderRadius: AuroraRadius.tile,
                  border: Border.all(
                    color: AuroraColors.inkBorder,
                    width: AuroraBorders.regular,
                  ),
                ),
                child: Icon(
                  icon,
                  size: a.of(AuroraSettingsCSizes.rowGlyph),
                  color: AuroraColors.ink,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: a.of(AuroraSpacing.space1) / 2,
                  children: [
                    Text(title, style: AuroraType.button),
                    Text(meta, style: AuroraType.helper),
                  ],
                ),
              ),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}
