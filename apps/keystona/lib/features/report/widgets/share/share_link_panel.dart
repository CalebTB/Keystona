import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_report_c.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../models/home_report.dart';
import '../../report_share_copy.dart';
import '../../services/report_link.dart';
import 'share_chip_row.dart';

/// The link card: the URL and Copy, what they see, when it stops working, and
/// how often it was opened with Turn off.
class ShareLinkPanel extends StatelessWidget {
  const ShareLinkPanel({
    super.key,
    required this.report,
    required this.mode,
    required this.expiry,
    required this.frozenDate,
    required this.now,
    required this.onCopy,
    required this.onMode,
    required this.onExpiry,
    required this.onTurnOff,
  });

  /// The published link, or null before the first share.
  final HomeReport? report;
  final ReportMode mode;
  final ReportExpiry expiry;

  /// "Oct 5, 2026", for the frozen-mode help line.
  final String frozenDate;
  final DateTime now;
  final VoidCallback onCopy;
  final ValueChanged<ReportMode> onMode;
  final ValueChanged<ReportExpiry> onExpiry;
  final VoidCallback onTurnOff;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final r = report;
    final gap = SizedBox(height: a.of(AuroraSpacing.space5));
    return Container(
      padding: a.all(AuroraSpacing.space6),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(color: AuroraColors.inkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _UrlField(
            text: r == null
                ? ReportShareCopy.linkNotMadeYet
                : ReportLink.displayUrl(
                    ReportLink.linkFor(r.linkToken),
                    keepStart: AuroraReportC.linkKeepStart,
                    keepEnd: AuroraReportC.linkKeepEnd,
                  ),
            onCopy: r == null ? null : onCopy,
          ),
          gap,
          Text(ReportShareCopy.whatTheySee, style: AuroraType.label),
          SizedBox(height: a.of(AuroraSpacing.space2)),
          ShareChipRow<ReportMode>(
            options: const [
              (ReportMode.live, ReportShareCopy.modeLive),
              (ReportMode.frozen, ReportShareCopy.modeFrozen),
            ],
            value: mode,
            onChanged: onMode,
          ),
          SizedBox(height: a.of(AuroraSpacing.space2)),
          Text(
            mode == ReportMode.live
                ? ReportShareCopy.modeLiveHelp
                : ReportShareCopy.modeFrozenHelp(frozenDate),
            style: AuroraType.helper,
          ),
          gap,
          Text(ReportShareCopy.linkStops, style: AuroraType.label),
          SizedBox(height: a.of(AuroraSpacing.space2)),
          ShareChipRow<ReportExpiry>(
            options: [
              for (final e in ReportExpiry.values)
                (e, ReportShareCopy.expiryLabel(e)),
            ],
            value: expiry,
            onChanged: onExpiry,
          ),
          if (r != null) ...[
            gap,
            const Divider(
              height: AuroraBorders.hairline,
              thickness: AuroraBorders.hairline,
              color: AuroraColors.inkBorder,
            ),
            gap,
            _ViewsRow(report: r, now: now, onTurnOff: onTurnOff),
          ],
        ],
      ),
    );
  }
}

class _UrlField extends StatelessWidget {
  const _UrlField({required this.text, required this.onCopy});

  final String text;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      constraints: BoxConstraints(
        minHeight: a.minControl(AuroraReportC.linkFieldMinHeight),
      ),
      padding: a.symmetric(horizontal: AuroraSpacing.space5),
      decoration: const BoxDecoration(
        color: AuroraColors.inkDisabledFill,
        borderRadius: AuroraRadius.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AuroraType.number.copyWith(color: AuroraColors.cobalt),
            ),
          ),
          AuroraPressable(
            onTap: onCopy,
            semanticLabel: ReportShareCopy.copy,
            enforceTouchTarget: true,
            child: Padding(
              padding: a.symmetric(horizontal: AuroraSpacing.space2),
              child: Text(
                ReportShareCopy.copy,
                style: AuroraType.buttonSm.copyWith(
                  color: onCopy == null
                      ? AuroraColors.inkPlaceholder
                      : AuroraColors.cobalt,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewsRow extends StatelessWidget {
  const _ViewsRow({
    required this.report,
    required this.now,
    required this.onTurnOff,
  });

  final HomeReport report;
  final DateTime now;
  final VoidCallback onTurnOff;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final last = report.lastViewedAt;
    final text = report.viewCount == 0
        ? ReportShareCopy.notOpenedYet
        : ReportShareCopy.opened(
            report.viewCount,
            last == null ? null : ReportShareCopy.ago(last, now),
          );
    return Row(
      children: [
        Icon(
          Icons.visibility_outlined,
          size: a.of(AuroraIconSizes.md),
          color: AuroraColors.inkSecondary,
        ),
        SizedBox(width: a.of(AuroraSpacing.space4)),
        Expanded(
          child: Text(
            text,
            style: AuroraType.bodySm.copyWith(color: AuroraColors.inkBody),
          ),
        ),
        SizedBox(width: a.of(AuroraSpacing.space3)),
        AuroraPressable(
          onTap: onTurnOff,
          semanticLabel: ReportShareCopy.turnOff,
          enforceTouchTarget: true,
          child: Text(
            ReportShareCopy.turnOff,
            style: AuroraType.buttonSm.copyWith(color: AuroraColors.coralDeep),
          ),
        ),
      ],
    );
  }
}
