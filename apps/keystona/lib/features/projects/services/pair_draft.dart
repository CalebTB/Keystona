import '../models/project_photo.dart';
import 'photo_grouping_service.dart';

/// The three steps of PairMaker / PairAlign.
enum PairStep { before, after, lineUp }

/// Slide or fade preview of the line-up step.
enum PairPreviewMode { slide, fade }

/// State of the pair flow: immutable, every change returns a new draft.
/// Pure Dart; the screen owns one and replaces it with `setState`.
class PairDraft {
  const PairDraft({
    this.step = PairStep.before,
    this.before,
    this.after,
    this.name = '',
    this.cover = false,
    this.mode = PairPreviewMode.slide,
  });

  final PairStep step;
  final ProjectPhoto? before;
  final ProjectPhoto? after;
  final String name;
  final bool cover;
  final PairPreviewMode mode;

  /// "Next" / "Save pair" is enabled.
  bool get canGo => switch (step) {
        PairStep.before => before != null,
        PairStep.after => after != null,
        PairStep.lineUp => name.trim().isNotEmpty,
      };

  /// Picking the before moves to the after and drops an after that is no
  /// longer later than the new before.
  PairDraft pickBefore(ProjectPhoto photo) {
    final keep = after != null && PhotoGroupingService.canBeAfter(photo, after!);
    return PairDraft(
      step: PairStep.after,
      before: photo,
      after: keep ? after : null,
      name: name,
      cover: cover,
      mode: mode,
    );
  }

  /// The after can only be a photo later than the before. [force] skips that
  /// check for a photo just taken (it is later by definition).
  PairDraft pickAfter(ProjectPhoto photo, {bool force = false}) {
    final b = before;
    if (b == null) return this;
    if (!force && !PhotoGroupingService.canBeAfter(b, photo)) return this;
    return copyWith(after: photo);
  }

  /// Next / back to a step; "Line up" needs both photos.
  PairDraft goTo(PairStep target) {
    if (target == PairStep.before) return copyWith(step: target);
    if (before == null) return this;
    if (target == PairStep.lineUp && after == null) return this;
    return copyWith(step: target);
  }

  PairDraft next() => switch (step) {
        PairStep.before => goTo(PairStep.after),
        PairStep.after => goTo(PairStep.lineUp),
        PairStep.lineUp => this,
      };

  PairDraft copyWith({
    PairStep? step,
    ProjectPhoto? after,
    String? name,
    bool? cover,
    PairPreviewMode? mode,
  }) =>
      PairDraft(
        step: step ?? this.step,
        before: before,
        after: after ?? this.after,
        name: name ?? this.name,
        cover: cover ?? this.cover,
        mode: mode ?? this.mode,
      );
}
