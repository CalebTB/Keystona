import 'package:freezed_annotation/freezed_annotation.dart';

part 'report_config.freezed.dart';

/// Who the report is for. Wire values match the server whitelist
/// (`_report_config_home`).
enum ReportPurpose {
  sell('sell'),
  insurance('insurance'),
  refi('refi'),
  me('me');

  const ReportPurpose(this.wire);
  final String wire;

  static ReportPurpose fromWire(Object? v) => ReportPurpose.values.firstWhere(
    (e) => e.wire == v,
    orElse: () => ReportPurpose.sell,
  );
}

/// How much money shows: every cost, totals only, or none.
enum ReportMoney {
  every('every'),
  totals('totals'),
  none('none');

  const ReportMoney(this.wire);
  final String wire;

  static ReportMoney fromWire(Object? v) => ReportMoney.values.firstWhere(
    (e) => e.wire == v,
    orElse: () => ReportMoney.totals,
  );
}

/// What happens to the original documents: a list of them, extra pages at the
/// end, or a separate ZIP.
enum ReportAttachments {
  list('list'),
  append('append'),
  zip('zip');

  const ReportAttachments(this.wire);
  final String wire;

  static ReportAttachments fromWire(Object? v) => ReportAttachments.values
      .firstWhere((e) => e.wire == v, orElse: () => ReportAttachments.list);
}

/// The six switchable sections. Keys are exactly the server's whitelist.
@Freezed(fromJson: false, toJson: false)
abstract class ReportSections with _$ReportSections {
  const ReportSections._();

  const factory ReportSections({
    @Default(true) bool glance,
    @Default(true) bool systems,
    @Default(true) bool improvements,
    @Default(false) bool log,
    @Default(false) bool belongings,
    @Default(false) bool emergency,
  }) = _ReportSections;

  Map<String, dynamic> toJson() => {
    'glance': glance,
    'systems': systems,
    'improvements': improvements,
    'log': log,
    'belongings': belongings,
    'emergency': emergency,
  };

  factory ReportSections.fromJson(Map<String, dynamic>? json) {
    final j = json ?? const <String, dynamic>{};
    return ReportSections(
      glance: j['glance'] as bool? ?? true,
      systems: j['systems'] as bool? ?? true,
      improvements: j['improvements'] as bool? ?? true,
      log: j['log'] as bool? ?? false,
      belongings: j['belongings'] as bool? ?? false,
      emergency: j['emergency'] as bool? ?? false,
    );
  }
}

/// The four privacy switches. Keys are exactly the server's whitelist.
@Freezed(fromJson: false, toJson: false)
abstract class ReportPrivacy with _$ReportPrivacy {
  const ReportPrivacy._();

  const factory ReportPrivacy({
    @Default(true) bool hidePrice,
    @Default(false) bool ownerLabel,
    @Default(true) bool maskSerials,
    @Default(false) bool hideInteriorPhotos,
  }) = _ReportPrivacy;

  Map<String, dynamic> toJson() => {
    'hide_price': hidePrice,
    'owner_label': ownerLabel,
    'mask_serials': maskSerials,
    'hide_interior_photos': hideInteriorPhotos,
  };

  factory ReportPrivacy.fromJson(Map<String, dynamic>? json) {
    final j = json ?? const <String, dynamic>{};
    return ReportPrivacy(
      hidePrice: j['hide_price'] as bool? ?? true,
      ownerLabel: j['owner_label'] as bool? ?? false,
      maskSerials: j['mask_serials'] as bool? ?? true,
      hideInteriorPhotos: j['hide_interior_photos'] as bool? ?? false,
    );
  }
}

/// What the owner chose for a Home History Report. [toJson] emits exactly the
/// keys the server accepts (any other key is rejected with 22023).
@Freezed(fromJson: false, toJson: false)
abstract class ReportConfig with _$ReportConfig {
  const ReportConfig._();

  const factory ReportConfig({
    @Default(ReportPurpose.sell) ReportPurpose purpose,
    @Default(ReportSections()) ReportSections sections,
    @Default(ReportMoney.totals) ReportMoney money,
    @Default(ReportPrivacy()) ReportPrivacy privacy,
    @Default(ReportAttachments.list) ReportAttachments attachments,

    /// Finished projects the owner picked (UUIDs).
    @Default(<String>[]) List<String> projectIds,
    @Default(false) bool includeInProgress,
  }) = _ReportConfig;

  Map<String, dynamic> toJson() => {
    'purpose': purpose.wire,
    'sections': sections.toJson(),
    'money': money.wire,
    'privacy': privacy.toJson(),
    'attachments': attachments.wire,
    'project_ids': projectIds,
    'include_in_progress': includeInProgress,
  };

  factory ReportConfig.fromJson(Map<String, dynamic>? json) {
    final j = json ?? const <String, dynamic>{};
    return ReportConfig(
      purpose: ReportPurpose.fromWire(j['purpose']),
      sections: ReportSections.fromJson(_map(j['sections'])),
      money: ReportMoney.fromWire(j['money']),
      privacy: ReportPrivacy.fromJson(_map(j['privacy'])),
      attachments: ReportAttachments.fromWire(j['attachments']),
      projectIds: [
        for (final id in (j['project_ids'] as List?) ?? const []) '$id',
      ],
      includeInProgress: j['include_in_progress'] as bool? ?? false,
    );
  }
}

/// Config of a one-project page. Keys are exactly the server's whitelist.
@Freezed(fromJson: false, toJson: false)
abstract class ProjectPageConfig with _$ProjectPageConfig {
  const ProjectPageConfig._();

  const factory ProjectPageConfig({
    @Default(false) bool showCost,
    @Default(true) bool showContractors,
    @Default(false) bool showNextTime,
  }) = _ProjectPageConfig;

  Map<String, dynamic> toJson() => {
    'show_cost': showCost,
    'show_contractors': showContractors,
    'show_next_time': showNextTime,
  };

  factory ProjectPageConfig.fromJson(Map<String, dynamic>? json) {
    final j = json ?? const <String, dynamic>{};
    return ProjectPageConfig(
      showCost: j['show_cost'] as bool? ?? false,
      showContractors: j['show_contractors'] as bool? ?? true,
      showNextTime: j['show_next_time'] as bool? ?? false,
    );
  }
}

Map<String, dynamic>? _map(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : null;
