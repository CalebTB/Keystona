import '../../models/home_snapshot.dart';

/// How a step circle and its meta line are drawn.
enum SetupStepState {
  /// Finished: check, strikethrough title.
  done,

  /// The first unfinished step: coral number (guide) or cobalt ring (day one).
  now,

  /// Started but not finished (some shutoffs set): cobalt progress ring.
  partial,

  /// Not started and not next.
  pending;

  /// State of [step] when [next] is the first unfinished step.
  static SetupStepState of(SetupStep step, SetupStep? next) {
    if (step.done) return done;
    if (step.progress > 0) return partial;
    if (next != null && next.id == step.id) return now;
    return pending;
  }
}
