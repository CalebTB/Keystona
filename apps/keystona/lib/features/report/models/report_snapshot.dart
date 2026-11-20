import 'package:freezed_annotation/freezed_annotation.dart';

import 'report_config.dart';
import 'report_json.dart';

part 'report_snapshot.freezed.dart';

enum ReportKind {
  home('home'),
  project('project');

  const ReportKind(this.wire);
  final String wire;

  static ReportKind fromWire(Object? v) => ReportKind.values.firstWhere(
    (e) => e.wire == v,
    orElse: () => ReportKind.home,
  );
}

/// Header facts. Purchase price and date are present only for a "Just for me"
/// file with the price switch off; a project page carries city and state only.
@Freezed(fromJson: false, toJson: false)
abstract class ReportProperty with _$ReportProperty {
  const ReportProperty._();

  const factory ReportProperty({
    String? street,
    String? city,
    String? state,
    String? zip,
    String? propertyType,
    int? yearBuilt,
    int? squareFeet,
    int? bedrooms,
    double? bathrooms,
    int? climateZone,
    double? purchasePrice,
    DateTime? purchaseDate,
  }) = _ReportProperty;

  factory ReportProperty.fromJson(Map<String, dynamic>? j) {
    final m = j ?? const <String, dynamic>{};
    return ReportProperty(
      street: ReportJson.str(m['street']),
      city: ReportJson.str(m['city']),
      state: ReportJson.str(m['state']),
      zip: ReportJson.str(m['zip']),
      propertyType: ReportJson.str(m['property_type']),
      yearBuilt: ReportJson.integer(m['year_built']),
      squareFeet: ReportJson.integer(m['square_feet']),
      bedrooms: ReportJson.integer(m['bedrooms']),
      bathrooms: ReportJson.number(m['bathrooms']),
      climateZone: ReportJson.integer(m['climate_zone']),
      purchasePrice: ReportJson.number(m['purchase_price']),
      purchaseDate: ReportJson.date(m['purchase_date']),
    );
  }
}

/// A system or appliance near or past the end of its expected life.
@Freezed(fromJson: false, toJson: false)
abstract class WorthKnowing with _$WorthKnowing {
  const factory WorthKnowing({
    required String name,
    @Default('system') String kind,
    int? installedYear,

    /// `end_of_life | past`.
    String? band,
    double? lifeUsedPct,
    double? replacementCost,
  }) = _WorthKnowing;

  factory WorthKnowing.fromJson(Map<String, dynamic> m) => WorthKnowing(
    name: ReportJson.str(m['name']) ?? '',
    kind: ReportJson.str(m['kind']) ?? 'system',
    installedYear: ReportJson.integer(m['installed_year']),
    band: ReportJson.str(m['band']),
    lifeUsedPct: ReportJson.number(m['life_used_pct']),
    replacementCost: ReportJson.number(m['replacement_cost']),
  );
}

/// The one thing that would raise the record score the most.
@Freezed(fromJson: false, toJson: false)
abstract class ReportSuggestion with _$ReportSuggestion {
  const factory ReportSuggestion({
    /// `task | service | project | system`.
    required String kind,
    required String title,
    DateTime? date,
    int? percentAfter,
  }) = _ReportSuggestion;

  static ReportSuggestion? fromJson(Map<String, dynamic>? m) => m == null
      ? null
      : ReportSuggestion(
          kind: ReportJson.str(m['kind']) ?? 'task',
          title: ReportJson.str(m['title']) ?? '',
          date: ReportJson.date(m['date']),
          percentAfter: ReportJson.integer(m['percent_after']),
        );
}

@Freezed(fromJson: false, toJson: false)
abstract class ReportGlance with _$ReportGlance {
  const factory ReportGlance({
    @Default(0) int recordPercent,
    @Default(0) int entriesTotal,
    @Default(0) int entriesDocumented,
    @Default(0) int tasksTotal,
    @Default(0) int tasksOnTime,
    @Default(0) int improvementsCount,

    /// Null when money is off.
    double? improvementsSpent,
    @Default(0) int warrantiesActive,
    ReportSuggestion? suggestion,
    @Default(<WorthKnowing>[]) List<WorthKnowing> worthKnowing,
  }) = _ReportGlance;

  factory ReportGlance.fromJson(Map<String, dynamic>? j) {
    final m = j ?? const <String, dynamic>{};
    return ReportGlance(
      recordPercent: ReportJson.integer(m['record_percent']) ?? 0,
      entriesTotal: ReportJson.integer(m['entries_total']) ?? 0,
      entriesDocumented: ReportJson.integer(m['entries_documented']) ?? 0,
      tasksTotal: ReportJson.integer(m['tasks_total']) ?? 0,
      tasksOnTime: ReportJson.integer(m['tasks_on_time']) ?? 0,
      improvementsCount: ReportJson.integer(m['improvements_count']) ?? 0,
      improvementsSpent: ReportJson.number(m['improvements_spent']),
      warrantiesActive: ReportJson.integer(m['warranties_active']) ?? 0,
      suggestion: ReportSuggestion.fromJson(ReportJson.map(m['suggestion'])),
      worthKnowing: [
        for (final e in ReportJson.maps(m['worth_knowing']))
          WorthKnowing.fromJson(e),
      ],
    );
  }
}

@Freezed(fromJson: false, toJson: false)
abstract class SystemRow with _$SystemRow {
  const factory SystemRow({
    required String name,
    String? brand,
    String? category,
    int? installedYear,
    DateTime? installedOn,
    @Default(false) bool estimated,
    int? lifeYears,
    double? lifeUsedPct,

    /// `plenty | aging | end_of_life | past`.
    String? band,
    @Default(0) int upkeepCount,
    DateTime? upkeepLast,

    /// `winter | spring | summer | fall`.
    String? upkeepSeason,
    DateTime? warrantyTo,

    /// Already masked by the server when masking is on.
    String? serial,
  }) = _SystemRow;

  factory SystemRow.fromJson(Map<String, dynamic> m) => SystemRow(
    name: ReportJson.str(m['name']) ?? '',
    brand: ReportJson.str(m['brand']),
    category: ReportJson.str(m['category']),
    installedYear: ReportJson.integer(m['installed_year']),
    installedOn: ReportJson.date(m['installed_on']),
    estimated: ReportJson.flag(m['estimated']),
    lifeYears: ReportJson.integer(m['life_years']),
    lifeUsedPct: ReportJson.number(m['life_used_pct']),
    band: ReportJson.str(m['band']),
    upkeepCount: ReportJson.integer(m['upkeep_count']) ?? 0,
    upkeepLast: ReportJson.date(m['upkeep_last']),
    upkeepSeason: ReportJson.str(m['upkeep_season']),
    warrantyTo: ReportJson.date(m['warranty_to']),
    serial: ReportJson.str(m['serial']),
  );
}

@Freezed(fromJson: false, toJson: false)
abstract class AppliancesSummary with _$AppliancesSummary {
  const factory AppliancesSummary({
    @Default(0) int count,
    double? avgAgeYears,
    @Default(0) int warrantiesActive,
  }) = _AppliancesSummary;

  factory AppliancesSummary.fromJson(Map<String, dynamic>? m) =>
      AppliancesSummary(
        count: ReportJson.integer(m?['count']) ?? 0,
        avgAgeYears: ReportJson.number(m?['avg_age_years']),
        warrantiesActive: ReportJson.integer(m?['warranties_active']) ?? 0,
      );
}

@Freezed(fromJson: false, toJson: false)
abstract class ComingUp with _$ComingUp {
  const factory ComingUp({
    required int year,

    /// `replace | task`.
    required String kind,
    required String name,
    double? cost,
  }) = _ComingUp;

  factory ComingUp.fromJson(Map<String, dynamic> m) => ComingUp(
    year: ReportJson.integer(m['year']) ?? 0,
    kind: ReportJson.str(m['kind']) ?? 'replace',
    name: ReportJson.str(m['name']) ?? '',
    cost: ReportJson.number(m['cost']),
  );
}

@Freezed(fromJson: false, toJson: false)
abstract class ReportSystems with _$ReportSystems {
  const factory ReportSystems({
    @Default(<SystemRow>[]) List<SystemRow> rows,
    @Default(AppliancesSummary()) AppliancesSummary appliances,
    @Default(<ComingUp>[]) List<ComingUp> comingUp,
  }) = _ReportSystems;

  factory ReportSystems.fromJson(Map<String, dynamic> m) => ReportSystems(
    rows: [for (final e in ReportJson.maps(m['rows'])) SystemRow.fromJson(e)],
    appliances: AppliancesSummary.fromJson(ReportJson.map(m['appliances'])),
    comingUp: [
      for (final e in ReportJson.maps(m['coming_up'])) ComingUp.fromJson(e),
    ],
  );
}

/// What stands behind a project's paid lines.
@Freezed(fromJson: false, toJson: false)
abstract class ProjectDocs with _$ProjectDocs {
  const ProjectDocs._();

  const factory ProjectDocs({
    @Default(0) int paidLines,
    @Default(0) int documentedLines,
    @Default(false) bool hasPermit,
    @Default(false) bool hasWarranty,
    @Default(true) bool ownerReported,
  }) = _ProjectDocs;

  factory ProjectDocs.fromJson(Map<String, dynamic>? m) => ProjectDocs(
    paidLines: ReportJson.integer(m?['paid_lines']) ?? 0,
    documentedLines: ReportJson.integer(m?['documented_lines']) ?? 0,
    hasPermit: ReportJson.flag(m?['has_permit']),
    hasWarranty: ReportJson.flag(m?['has_warranty']),
    ownerReported: ReportJson.flag(m?['owner_reported'], fallback: true),
  );
}

@Freezed(fromJson: false, toJson: false)
abstract class ProjectPair with _$ProjectPair {
  const factory ProjectPair({String? beforePath, String? afterPath}) =
      _ProjectPair;

  static ProjectPair? fromJson(Map<String, dynamic>? m) => m == null
      ? null
      : ProjectPair(
          beforePath: ReportJson.str(m['before_path']),
          afterPath: ReportJson.str(m['after_path']),
        );
}

/// One project entry (on the Improvements page or alone on a project page).
@Freezed(fromJson: false, toJson: false)
abstract class ProjectEntry with _$ProjectEntry {
  const factory ProjectEntry({
    required String id,
    required String name,
    String? workType,

    /// `completed | in_progress | on_hold`.
    @Default('completed') String status,
    DateTime? startedOn,
    DateTime? finishedOn,
    int? durationDays,

    /// Null when the cost switch or money mode hides it.
    double? cost,
    @Default(0) int photoCount,
    ProjectPair? pair,

    /// Company names (people names only when the owner label is off).
    @Default(<String>[]) List<String> contractors,
    @Default(0) int phaseTotal,
    @Default(0) int phaseDone,
    @Default(ProjectDocs()) ProjectDocs docs,

    /// Present only on a project page with the notes switch on.
    String? nextTimeNotes,
  }) = _ProjectEntry;

  factory ProjectEntry.fromJson(Map<String, dynamic> m) => ProjectEntry(
    id: ReportJson.str(m['id']) ?? '',
    name: ReportJson.str(m['name']) ?? '',
    workType: ReportJson.str(m['work_type']),
    status: ReportJson.str(m['status']) ?? 'completed',
    startedOn: ReportJson.date(m['started_on']),
    finishedOn: ReportJson.date(m['finished_on']),
    durationDays: ReportJson.integer(m['duration_days']),
    cost: ReportJson.number(m['cost']),
    photoCount: ReportJson.integer(m['photo_count']) ?? 0,
    pair: ProjectPair.fromJson(ReportJson.map(m['pair'])),
    contractors: ReportJson.strings(m['contractors']),
    phaseTotal: ReportJson.integer(m['phase_total']) ?? 0,
    phaseDone: ReportJson.integer(m['phase_done']) ?? 0,
    docs: ProjectDocs.fromJson(ReportJson.map(m['docs'])),
    nextTimeNotes: ReportJson.str(m['next_time_notes']),
  );
}

@Freezed(fromJson: false, toJson: false)
abstract class LogEntry with _$LogEntry {
  const factory LogEntry({
    /// `task | service`.
    required String kind,
    DateTime? date,
    required String title,
    String? provider,
    double? cost,
    @Default(false) bool documented,
  }) = _LogEntry;

  factory LogEntry.fromJson(Map<String, dynamic> m) => LogEntry(
    kind: ReportJson.str(m['kind']) ?? 'task',
    date: ReportJson.date(m['date']),
    title: ReportJson.str(m['title']) ?? '',
    provider: ReportJson.str(m['provider']),
    cost: ReportJson.number(m['cost']),
    documented: ReportJson.flag(m['documented']),
  );
}

@Freezed(fromJson: false, toJson: false)
abstract class BelongingItem with _$BelongingItem {
  const factory BelongingItem({
    required String name,
    String? brand,
    String? model,
    int? purchaseYear,
    double? value,
    String? serial,

    /// Storage paths; empty when interior photos are left out.
    @Default(<String>[]) List<String> photos,
  }) = _BelongingItem;

  factory BelongingItem.fromJson(Map<String, dynamic> m) => BelongingItem(
    name: ReportJson.str(m['name']) ?? '',
    brand: ReportJson.str(m['brand']),
    model: ReportJson.str(m['model']),
    purchaseYear: ReportJson.integer(m['purchase_year']),
    value: ReportJson.number(m['value']),
    serial: ReportJson.str(m['serial']),
    photos: ReportJson.strings(m['photos']),
  );
}

@Freezed(fromJson: false, toJson: false)
abstract class BelongingRoom with _$BelongingRoom {
  const factory BelongingRoom({
    required String room,
    @Default(<BelongingItem>[]) List<BelongingItem> items,
  }) = _BelongingRoom;

  factory BelongingRoom.fromJson(Map<String, dynamic> m) => BelongingRoom(
    room: ReportJson.str(m['room']) ?? '',
    items: [
      for (final e in ReportJson.maps(m['items'])) BelongingItem.fromJson(e),
    ],
  );
}

@Freezed(fromJson: false, toJson: false)
abstract class ReportDocument with _$ReportDocument {
  const factory ReportDocument({
    required String id,
    required String title,
    String? type,
    String? category,
    DateTime? date,
    int? pages,
    String? mimeType,

    /// Only when the originals travel with the report (append or zip).
    String? filePath,
  }) = _ReportDocument;

  factory ReportDocument.fromJson(Map<String, dynamic> m) => ReportDocument(
    id: ReportJson.str(m['id']) ?? '',
    title: ReportJson.str(m['title']) ?? '',
    type: ReportJson.str(m['type']),
    category: ReportJson.str(m['category']),
    date: ReportJson.date(m['date']),
    pages: ReportJson.integer(m['pages']),
    mimeType: ReportJson.str(m['mime_type']),
    filePath: ReportJson.str(m['file_path']),
  );
}

@Freezed(fromJson: false, toJson: false)
abstract class ReportDocuments with _$ReportDocuments {
  const factory ReportDocuments({
    @Default(ReportAttachments.list) ReportAttachments mode,
    @Default(<ReportDocument>[]) List<ReportDocument> items,
  }) = _ReportDocuments;

  factory ReportDocuments.fromJson(Map<String, dynamic> m) => ReportDocuments(
    mode: ReportAttachments.fromWire(m['mode']),
    items: [
      for (final e in ReportJson.maps(m['items'])) ReportDocument.fromJson(e),
    ],
  );
}

@Freezed(fromJson: false, toJson: false)
abstract class EmergencyShutoff with _$EmergencyShutoff {
  const factory EmergencyShutoff({
    required String utility,
    String? location,
    String? valveType,
  }) = _EmergencyShutoff;

  factory EmergencyShutoff.fromJson(Map<String, dynamic> m) => EmergencyShutoff(
    utility: ReportJson.str(m['utility']) ?? '',
    location: ReportJson.str(m['location']),
    valveType: ReportJson.str(m['valve_type']),
  );
}

@Freezed(fromJson: false, toJson: false)
abstract class EmergencyContactLine with _$EmergencyContactLine {
  const factory EmergencyContactLine({
    required String category,
    String? company,

    /// Null when the owner label is on.
    String? name,
  }) = _EmergencyContactLine;

  factory EmergencyContactLine.fromJson(Map<String, dynamic> m) =>
      EmergencyContactLine(
        category: ReportJson.str(m['category']) ?? '',
        company: ReportJson.str(m['company']),
        name: ReportJson.str(m['name']),
      );
}

@Freezed(fromJson: false, toJson: false)
abstract class EmergencyInsurance with _$EmergencyInsurance {
  const factory EmergencyInsurance({
    String? carrier,
    String? policyType,

    /// Always masked (last 4).
    String? policy,
  }) = _EmergencyInsurance;

  static EmergencyInsurance? fromJson(Map<String, dynamic>? m) => m == null
      ? null
      : EmergencyInsurance(
          carrier: ReportJson.str(m['carrier']),
          policyType: ReportJson.str(m['policy_type']),
          policy: ReportJson.str(m['policy']),
        );
}

@Freezed(fromJson: false, toJson: false)
abstract class ReportEmergency with _$ReportEmergency {
  const factory ReportEmergency({
    @Default(<EmergencyShutoff>[]) List<EmergencyShutoff> shutoffs,
    @Default(<EmergencyContactLine>[]) List<EmergencyContactLine> contacts,
    EmergencyInsurance? insurance,
  }) = _ReportEmergency;

  factory ReportEmergency.fromJson(Map<String, dynamic> m) => ReportEmergency(
    shutoffs: [
      for (final e in ReportJson.maps(m['shutoffs']))
        EmergencyShutoff.fromJson(e),
    ],
    contacts: [
      for (final e in ReportJson.maps(m['contacts']))
        EmergencyContactLine.fromJson(e),
    ],
    insurance: EmergencyInsurance.fromJson(ReportJson.map(m['insurance'])),
  );
}

/// The server-built snapshot (`build_home_report` / `build_project_page`).
/// A section the owner left off is null. Parsing never throws on a missing
/// optional value.
@Freezed(fromJson: false, toJson: false)
abstract class ReportSnapshot with _$ReportSnapshot {
  const ReportSnapshot._();

  const factory ReportSnapshot({
    @Default(1) int version,
    @Default(ReportKind.home) ReportKind kind,
    DateTime? generatedOn,

    /// The config the server applied (defaults filled in). For a project page
    /// read [projectConfig].
    @Default(ReportConfig()) ReportConfig config,
    @Default(ProjectPageConfig()) ProjectPageConfig projectConfig,
    @Default(ReportProperty()) ReportProperty property,
    ReportGlance? glance,
    ReportSystems? systems,
    List<ProjectEntry>? improvements,
    List<LogEntry>? log,
    List<BelongingRoom>? belongings,
    ReportDocuments? documents,
    ReportEmergency? emergency,

    /// Set on a project page.
    ProjectEntry? project,
  }) = _ReportSnapshot;

  factory ReportSnapshot.fromJson(Map<String, dynamic> json) {
    final kind = ReportKind.fromWire(json['kind']);
    final cfg = ReportJson.map(json['config']);
    final improvements = ReportJson.map(json['improvements']);
    final log = ReportJson.map(json['log']);
    final belongings = ReportJson.map(json['belongings']);
    final glance = ReportJson.map(json['glance']);
    final systems = ReportJson.map(json['systems']);
    final documents = ReportJson.map(json['documents']);
    final emergency = ReportJson.map(json['emergency']);
    final project = ReportJson.map(json['project']);
    return ReportSnapshot(
      version: ReportJson.integer(json['version']) ?? 1,
      kind: kind,
      generatedOn: ReportJson.date(json['generated_on']),
      config: kind == ReportKind.home
          ? ReportConfig.fromJson(cfg)
          : const ReportConfig(),
      projectConfig: kind == ReportKind.project
          ? ProjectPageConfig.fromJson(cfg)
          : const ProjectPageConfig(),
      property: ReportProperty.fromJson(ReportJson.map(json['property'])),
      glance: glance == null ? null : ReportGlance.fromJson(glance),
      systems: systems == null ? null : ReportSystems.fromJson(systems),
      improvements: improvements == null
          ? null
          : [
              for (final e in ReportJson.maps(improvements['items']))
                ProjectEntry.fromJson(e),
            ],
      log: log == null
          ? null
          : [
              for (final e in ReportJson.maps(log['entries']))
                LogEntry.fromJson(e),
            ],
      belongings: belongings == null
          ? null
          : [
              for (final e in ReportJson.maps(belongings['rooms']))
                BelongingRoom.fromJson(e),
            ],
      documents: documents == null ? null : ReportDocuments.fromJson(documents),
      emergency: emergency == null ? null : ReportEmergency.fromJson(emergency),
      project: project == null ? null : ProjectEntry.fromJson(project),
    );
  }
}
