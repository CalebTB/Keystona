import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/report_config.dart';
import '../services/report_presets.dart';

part 'report_draft_provider.g.dart';

/// What the owner is choosing in the builder (one draft per property).
///
/// `autoDispose` and keyed by property: closing the builder drops it, and a
/// draft for one home can never show on another. Nothing writes here from
/// `build()`: the screen seeds it once from `initState` via [seed].
///
/// Switching purpose keeps the owner's overrides: going back to a purpose
/// restores what was set on it, while the picked projects, the in-progress
/// switch and the documents choice follow the draft (they are not per purpose).
@riverpod
class ReportDraft extends _$ReportDraft {
  final Map<ReportPurpose, ReportConfig> _remembered = {};
  bool _seeded = false;
  bool _projectsChosen = false;

  @override
  ReportConfig build(String propertyId) =>
      ReportPresets.forPurpose(ReportPurpose.sell);

  /// Applies the starting config once; later calls are ignored. A [config]
  /// from an earlier report counts as a choice of projects already made.
  ///
  /// [preselectProjectId] (from "Open the report" on a finished project) turns
  /// Improvements on and adds that project to the picked ones, once.
  void seed(ReportConfig? config, {String? preselectProjectId}) {
    if (_seeded) return;
    _seeded = true;
    if (config != null) {
      _projectsChosen = true;
      state = config;
    }
    if (preselectProjectId != null) {
      _projectsChosen = true;
      final ids = state.projectIds;
      state = state.copyWith(
        sections: ReportPresets.withSection(
          state.sections,
          ReportSection.improvements,
          true,
        ),
        projectIds: ids.contains(preselectProjectId)
            ? ids
            : [...ids, preselectProjectId],
      );
    }
  }

  /// Checks the default projects the first time the list is known, unless the
  /// owner (or an earlier report) already chose.
  void applyDefaultProjects(List<String> ids) {
    if (_projectsChosen) return;
    _projectsChosen = true;
    state = state.copyWith(projectIds: ids);
  }

  void setPurpose(ReportPurpose purpose) {
    if (purpose == state.purpose) return;
    _remembered[state.purpose] = state;
    final back = _remembered[purpose];
    final next = back == null
        ? ReportPresets.forPurpose(purpose, base: state)
        : back.copyWith(
            projectIds: state.projectIds,
            includeInProgress: state.includeInProgress,
            attachments: state.attachments,
          );
    state = next;
  }

  void setSection(ReportSection section, bool on) => state = state.copyWith(
    sections: ReportPresets.withSection(state.sections, section, on),
  );

  void setMoney(ReportMoney money) => state = state.copyWith(money: money);

  void setPrivacy(ReportPrivacy privacy) =>
      state = state.copyWith(privacy: privacy);

  void setAttachments(ReportAttachments value) =>
      state = state.copyWith(attachments: value);

  void setProjects(List<String> ids, {required bool includeInProgress}) {
    _projectsChosen = true;
    state = state.copyWith(
      projectIds: ids,
      includeInProgress: includeInProgress,
    );
  }
}
