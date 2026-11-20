import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;

import '../../../../core/theme/aurora_report_a.dart';
import '../../../../core/theme/aurora_report_d.dart';
import '../../models/report_snapshot.dart';
import '../../report_copy.dart';
import '../report_link.dart';
import 'pdf_kit.dart';
import 'project_page_copy.dart';
import 'report_render_input.dart';

/// Renders the one-page project link PDF from a `kind = project` snapshot:
/// the before / after photos, the facts the owner chose to show, who did the
/// work, the proof marks and a QR to the live link. Everything printed comes
/// from the snapshot (the server already left out what the switches hide);
/// [compress] is false only in tests that read the bytes.
Future<Uint8List> buildProjectPdf(
  ReportSnapshot s,
  ReportRenderInput input, {
  bool compress = true,
}) async {
  final project = s.project;
  if (project == null) {
    throw ArgumentError('A project page needs a project in the snapshot.');
  }
  final fonts = await PdfKit.loadFonts(input.fonts);
  final doc = pw.Document(
    title: project.name,
    creator: ReportCopy.pdfCreator,
    compress: compress,
  );
  final place = ProjectPageCopy.place(s.property.city, s.property.state);
  final dateLabel = ProjectPageCopy.date(s.generatedOn);
  doc.addPage(
    pw.Page(
      pageTheme: PdfKit.pageTheme(fonts),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          PdfKit.header(fonts, code: input.code, dateLabel: dateLabel),
          pw.SizedBox(height: AuroraReportA.sectionGap),
          _Title(project: project, place: place, fonts: fonts),
          pw.SizedBox(height: AuroraReportA.sectionGap),
          ..._photos(project, input, fonts),
          ..._facts(s, project, fonts),
          ..._notes(s, project, fonts),
          pw.Spacer(),
          _Closing(input: input, fonts: fonts),
          pw.SizedBox(height: AuroraReportA.footerGap),
          PdfKit.footer(
            context,
            fonts,
            addressLine: place ?? '',
            label: ProjectPageCopy.footerLabel,
          ),
        ],
      ),
    ),
  );
  return doc.save();
}

class _Title extends pw.StatelessWidget {
  _Title({required this.project, required this.place, required this.fonts});

  final ProjectEntry project;
  final String? place;
  final ReportFonts fonts;

  @override
  pw.Widget build(pw.Context context) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        ProjectPageCopy.eyebrow(project, place),
        style: PdfKit.mono(fonts),
      ),
      pw.SizedBox(height: AuroraReportD.pdfTitleGap),
      pw.Text(
        project.name,
        style: PdfKit.heading(
          fonts,
        ).copyWith(fontSize: AuroraReportA.titleSize),
      ),
    ],
  );
}

List<pw.Widget> _photos(
  ProjectEntry project,
  ReportRenderInput input,
  ReportFonts fonts,
) {
  final pair = project.pair;
  final before = pair?.beforePath == null
      ? null
      : input.photos[pair!.beforePath];
  final after = pair?.afterPath == null ? null : input.photos[pair!.afterPath];
  if (before == null && after == null) return const [];
  return [
    pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: _Photo(
            bytes: before,
            label: ProjectPageCopy.before,
            fonts: fonts,
          ),
        ),
        pw.SizedBox(width: AuroraReportD.pdfPhotoGap),
        pw.Expanded(
          child: _Photo(
            bytes: after,
            label: ProjectPageCopy.after,
            fonts: fonts,
          ),
        ),
      ],
    ),
    pw.SizedBox(height: AuroraReportA.sectionGap),
  ];
}

class _Photo extends pw.StatelessWidget {
  _Photo({required this.bytes, required this.label, required this.fonts});

  final Uint8List? bytes;
  final String label;
  final ReportFonts fonts;

  @override
  pw.Widget build(pw.Context context) {
    final data = bytes;
    return pw.Container(
      height: AuroraReportD.pdfPhotoHeight,
      decoration: pw.BoxDecoration(
        color: PdfKit.color(AuroraReportA.rule),
        borderRadius: pw.BorderRadius.circular(AuroraReportD.pdfPhotoRadius),
        image: data == null
            ? null
            : pw.DecorationImage(
                image: pw.MemoryImage(data),
                fit: pw.BoxFit.cover,
              ),
      ),
      padding: const pw.EdgeInsets.all(AuroraReportD.pdfLabelInset),
      alignment: pw.Alignment.topLeft,
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(
          horizontal: AuroraReportD.pdfLabelInset,
          vertical: AuroraReportD.pdfLabelPad,
        ),
        decoration: pw.BoxDecoration(
          color: PdfKit.color(AuroraReportA.paper),
          borderRadius: pw.BorderRadius.circular(AuroraReportD.pdfPillRadius),
        ),
        child: pw.Text(label, style: PdfKit.mono(fonts)),
      ),
    );
  }
}

List<pw.Widget> _facts(ReportSnapshot s, ProjectEntry p, ReportFonts fonts) {
  final rows = ProjectPageCopy.facts(s, p);
  final who = s.projectConfig.showContractors
      ? p.contractors
      : const <String>[];
  return [
    for (final r in rows) _FactRow(label: r.$1, value: r.$2, fonts: fonts),
    if (who.isNotEmpty)
      _FactRow(label: ProjectPageCopy.who, value: who.join(', '), fonts: fonts),
    pw.SizedBox(height: AuroraReportA.rowGap),
    _ProofRow(project: p, fonts: fonts),
    pw.SizedBox(height: AuroraReportA.sectionGap),
  ];
}

class _FactRow extends pw.StatelessWidget {
  _FactRow({required this.label, required this.value, required this.fonts});

  final String label;
  final String value;
  final ReportFonts fonts;

  @override
  pw.Widget build(pw.Context context) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: AuroraReportD.pdfFactPad),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: AuroraReportD.pdfFactLabelWidth,
          child: pw.Text(label.toUpperCase(), style: PdfKit.mono(fonts)),
        ),
        pw.Expanded(child: pw.Text(value, style: PdfKit.body(fonts))),
      ],
    ),
  );
}

class _ProofRow extends pw.StatelessWidget {
  _ProofRow({required this.project, required this.fonts});

  final ProjectEntry project;
  final ReportFonts fonts;

  @override
  pw.Widget build(pw.Context context) {
    final documented = !project.docs.ownerReported;
    return pw.Row(
      children: [
        PdfKit.trustMark(documented: documented),
        pw.SizedBox(width: AuroraReportA.rowGap),
        pw.Text(ProjectPageCopy.proof(project), style: PdfKit.small(fonts)),
      ],
    );
  }
}

List<pw.Widget> _notes(ReportSnapshot s, ProjectEntry p, ReportFonts fonts) {
  // Printed only when the owner switched them on AND the server sent them.
  final note = s.projectConfig.showNextTime ? p.nextTimeNotes : null;
  if (note == null || note.trim().isEmpty) return const [];
  return [
    pw.Text(ProjectPageCopy.nextTime.toUpperCase(), style: PdfKit.mono(fonts)),
    pw.SizedBox(height: AuroraReportA.rowGap),
    pw.Text(ProjectPageCopy.clip(note), style: PdfKit.body(fonts)),
  ];
}

class _Closing extends pw.StatelessWidget {
  _Closing({required this.input, required this.fonts});

  final ReportRenderInput input;
  final ReportFonts fonts;

  @override
  pw.Widget build(pw.Context context) {
    final link = input.link;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Divider(
          thickness: AuroraReportA.ruleWidth,
          color: PdfKit.color(AuroraReportA.rule),
        ),
        pw.SizedBox(height: AuroraReportD.pdfRuleGap),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            if (link != null) ...[
              PdfKit.qr(link.toString()),
              pw.SizedBox(width: AuroraReportD.pdfQrGap),
            ],
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (link != null)
                    pw.Text(
                      ReportLink.displayUrl(link),
                      style: PdfKit.mono(fonts),
                    ),
                  pw.SizedBox(height: AuroraReportA.rowGap),
                  pw.Text(ReportCopy.pdfDisclaimer, style: PdfKit.small(fonts)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
