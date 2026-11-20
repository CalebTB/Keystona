import '../models/report_config.dart';

/// The six sections, in builder order.
enum ReportSection { glance, systems, improvements, log, belongings, emergency }

/// Pure rules for the builder: purpose defaults and the page count.
abstract final class ReportPresets {
  /// Pages each section adds (kit: log and belongings take 2).
  static const Map<ReportSection, int> sectionPages = {
    ReportSection.glance: 1,
    ReportSection.systems: 1,
    ReportSection.improvements: 1,
    ReportSection.log: 2,
    ReportSection.belongings: 2,
    ReportSection.emergency: 1,
  };

  /// "about +18 pages" on the "Add them to the end" card.
  static const int appendixEstimatePages = 18;

  /// Defaults for [purpose] (kit preset matrix). Keeps [projectIds] and
  /// [includeInProgress] from [base] when given: switching purpose never
  /// drops the projects the owner picked.
  static ReportConfig forPurpose(ReportPurpose purpose, {ReportConfig? base}) {
    final justMe = purpose == ReportPurpose.me;
    return ReportConfig(
      purpose: purpose,
      sections: ReportSections(
        glance: true,
        systems: true,
        improvements: true,
        log: justMe,
        belongings: purpose == ReportPurpose.insurance,
        emergency: justMe,
      ),
      money: switch (purpose) {
        ReportPurpose.sell => ReportMoney.totals,
        ReportPurpose.insurance => ReportMoney.every,
        ReportPurpose.refi => ReportMoney.totals,
        ReportPurpose.me => ReportMoney.every,
      },
      privacy: ReportPrivacy(
        hidePrice: !justMe,
        ownerLabel: purpose == ReportPurpose.sell,
        maskSerials: !justMe,
        hideInteriorPhotos: false,
      ),
      attachments: base?.attachments ?? ReportAttachments.list,
      projectIds: base?.projectIds ?? const [],
      includeInProgress: base?.includeInProgress ?? false,
    );
  }

  static bool isOn(ReportSections s, ReportSection section) =>
      switch (section) {
        ReportSection.glance => s.glance,
        ReportSection.systems => s.systems,
        ReportSection.improvements => s.improvements,
        ReportSection.log => s.log,
        ReportSection.belongings => s.belongings,
        ReportSection.emergency => s.emergency,
      };

  static ReportSections withSection(
    ReportSections s,
    ReportSection section,
    bool on,
  ) => switch (section) {
    ReportSection.glance => s.copyWith(glance: on),
    ReportSection.systems => s.copyWith(systems: on),
    ReportSection.improvements => s.copyWith(improvements: on),
    ReportSection.log => s.copyWith(log: on),
    ReportSection.belongings => s.copyWith(belongings: on),
    ReportSection.emergency => s.copyWith(emergency: on),
  };

  /// Pages one section adds; 0 when it is off.
  static int pagesFor(ReportConfig config, ReportSection section) =>
      isOn(config.sections, section) ? sectionPages[section]! : 0;

  /// Sum of section pages, plus [documentPages] (or the estimate) when the
  /// documents are added to the end.
  static int pageCount(ReportConfig config, {int? documentPages}) {
    var total = 0;
    for (final section in ReportSection.values) {
      total += pagesFor(config, section);
    }
    if (config.attachments == ReportAttachments.append) {
      total += documentPages ?? appendixEstimatePages;
    }
    return total;
  }

  /// A link or QR is public, so it can never carry the Emergency section.
  static bool linkAllowed(ReportConfig config) => !config.sections.emergency;
}
