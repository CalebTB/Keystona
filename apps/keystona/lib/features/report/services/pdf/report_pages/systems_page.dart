import 'package:pdf/widgets.dart' as pw;

import '../../../../../core/theme/aurora_report_a.dart';
import '../../../../../core/theme/aurora_report_c.dart';
import '../../../models/report_snapshot.dart';
import '../../../report_pdf_copy.dart';
import '../pdf_kit.dart';
import 'documents_block.dart';
import 'pdf_context.dart';
import 'report_format.dart';

/// "Systems & upkeep": one row per system, the appliances line, what is
/// coming up in five years, and the list of documents on file.
abstract final class SystemsPage {
  static const Map<String, String> _seasons = {
    'winter': 'winter',
    'spring': 'spring',
    'summer': 'summer',
    'fall': 'fall',
  };

  static pw.Page build(PdfContext c) {
    final s = c.snapshot.systems ?? const ReportSystems();
    final entries = c.snapshot.glance?.entriesTotal;
    return c.sectionPage(
      (_) => [
        c.title(ReportPdfCopy.systemsTitle),
        _head(c),
        for (final r in s.rows) _row(c, r),
        if (s.appliances.count > 0) _appliances(c, s.appliances),
        if (s.comingUp.isNotEmpty) ...[
          c.gap(AuroraReportA.sectionGap),
          c.monoLabel(ReportPdfCopy.comingUp),
          c.gap(),
          for (final u in s.comingUp) _coming(c, u),
        ],
        if (entries != null && entries > 0) ...[
          c.gap(AuroraReportA.sectionGap),
          c.text(ReportPdfCopy.entriesNote(entries), c.small),
        ],
        ...DocumentsBlock.build(c),
      ],
    );
  }

  static const int _wName = 5;
  static const int _wLife = 3;
  static const int _wUpkeep = 5;
  static const int _wWarranty = 4;

  static pw.Widget _cols(
    PdfContext c, {
    required pw.Widget name,
    required pw.Widget life,
    required pw.Widget upkeep,
    required pw.Widget warranty,
  }) => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.center,
    children: [
      pw.Expanded(flex: _wName, child: name),
      pw.Expanded(flex: _wLife, child: life),
      pw.Expanded(flex: _wUpkeep, child: upkeep),
      pw.Expanded(flex: _wWarranty, child: warranty),
    ],
  );

  static pw.Widget _head(PdfContext c) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: AuroraReportC.tableRuleGap),
    child: _cols(
      c,
      name: c.monoLabel(ReportPdfCopy.colSystem),
      life: c.monoLabel(ReportPdfCopy.colLife),
      upkeep: c.monoLabel(ReportPdfCopy.colUpkeep),
      warranty: c.monoLabel(ReportPdfCopy.colWarranty),
    ),
  );

  static pw.Widget _line(PdfContext c, pw.Widget child) => pw.Column(
    children: [
      c.rule(),
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(
          vertical: AuroraReportC.tableRuleGap,
        ),
        child: child,
      ),
    ],
  );

  static pw.Widget _bar(double pct, String? band) {
    final fraction = (pct / 100).clamp(0.0, 1.0);
    final filled = (fraction * _scale).round().clamp(1, _scale - 1);
    final aging = band == 'aging' || band == 'end_of_life' || band == 'past';
    return pw.Padding(
      padding: const pw.EdgeInsets.only(right: AuroraReportA.footerGap),
      child: pw.Stack(
        children: [
          pw.Container(
            height: AuroraReportC.lifeBarHeight,
            decoration: pw.BoxDecoration(
              borderRadius: const pw.BorderRadius.all(
                pw.Radius.circular(AuroraReportC.lifeBarRadius),
              ),
              border: pw.Border.all(
                color: PdfKit.color(AuroraReportA.rule),
                width: AuroraReportC.lifeBarStroke,
              ),
            ),
          ),
          pw.Row(
            children: [
              pw.Expanded(
                flex: filled,
                child: pw.Container(
                  height: AuroraReportC.lifeBarHeight,
                  color: PdfKit.color(
                    aging ? AuroraReportA.amber : AuroraReportA.cobalt,
                  ),
                ),
              ),
              pw.Expanded(flex: _scale - filled, child: pw.SizedBox()),
            ],
          ),
        ],
      ),
    );
  }

  static const int _scale = 100;

  static String _upkeepText(SystemRow r) {
    if (r.upkeepCount <= 0) return ReportPdfCopy.nothingOnRecord;
    final season = _seasons[r.upkeepSeason];
    if (r.upkeepCount > 1) {
      return season != null
          ? ReportPdfCopy.servedEvery(season, r.upkeepCount)
          : ReportPdfCopy.servedTimes(r.upkeepCount);
    }
    return r.upkeepLast != null
        ? ReportPdfCopy.servedOn(ReportFormat.monthYear(r.upkeepLast!))
        : ReportPdfCopy.servedTimes(1);
  }

  static pw.Widget _row(PdfContext c, SystemRow r) {
    final sub = [
      ?r.brand,
      if (r.installedYear != null) '${r.installedYear}',
    ].join(' · ');
    return _line(
      c,
      _cols(
        c,
        name: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            c.text(r.name, c.bold),
            if (sub.isNotEmpty) c.text(sub, c.small),
          ],
        ),
        life: r.lifeUsedPct == null
            ? pw.SizedBox()
            : _bar(r.lifeUsedPct!, r.band),
        upkeep: c.trust(r.upkeepCount > 0, _upkeepText(r)),
        warranty: c.text(
          r.warrantyTo == null
              ? '-'
              : ReportPdfCopy.warrantyTo(r.warrantyTo!.year),
          r.warrantyTo == null
              ? c.small
              : c.colored(c.boldSmall, AuroraReportA.olive),
        ),
      ),
    );
  }

  static pw.Widget _appliances(PdfContext c, AppliancesSummary a) => _line(
    c,
    _cols(
      c,
      name: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          c.text(ReportPdfCopy.appliancesName(a.count), c.bold),
          c.text(ReportPdfCopy.appliancesSub(a.avgAgeYears), c.small),
        ],
      ),
      life: pw.SizedBox(),
      upkeep: pw.SizedBox(),
      warranty: c.text(
        a.warrantiesActive > 0
            ? ReportPdfCopy.appliancesWarranty(a.warrantiesActive)
            : '-',
        a.warrantiesActive > 0
            ? c.colored(c.boldSmall, AuroraReportA.olive)
            : c.small,
      ),
    ),
  );

  static pw.Widget _coming(PdfContext c, ComingUp u) {
    final cost = ReportFormat.money(u.cost);
    return _line(
      c,
      pw.Row(
        children: [
          pw.SizedBox(
            width: AuroraReportC.yearColumn,
            child: c.text('${u.year}', c.bold),
          ),
          pw.Expanded(
            child: c.text(
              u.kind == 'replace'
                  ? ReportPdfCopy.replace(u.name.toLowerCase())
                  : u.name,
              c.body,
            ),
          ),
          c.text(cost == null ? '-' : ReportPdfCopy.about(cost), c.small),
        ],
      ),
    );
  }
}
