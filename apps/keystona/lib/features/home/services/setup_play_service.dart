import '../models/home_snapshot.dart';
import 'home_state_service.dart';
import 'setup_steps_service.dart';

/// What the setup guide should animate for one change of the snapshot: the
/// steps that just finished, where the one-liner's ring starts from, and
/// whether this was the last step. Passed down to whichever layout shows
/// after the change (identity matters: a new play restarts the motion).
class SetupPlay {
  const SetupPlay({
    required this.fresh,
    required this.fromFraction,
    required this.finish,
  });

  /// Steps that turned done with this change.
  final Set<SetupStepId> fresh;

  /// Done steps over all steps before the change (the ring's start).
  final double fromFraction;

  /// The last step finished: the keystone drops and "Your home is set up."
  /// shows before Home moves on.
  final bool finish;
}

/// Decides whether a snapshot change plays the A8 motion. Pure.
abstract final class SetupPlayService {
  /// The play for [before] to [after], or null when nothing finished, the
  /// guide is hidden, or every finished step already played this session
  /// ([played]).
  static SetupPlay? plan({
    required HomeSnapshot before,
    required HomeSnapshot after,
    required Set<SetupStepId> played,
  }) {
    if (before.setupHidden || after.setupHidden) return null;
    final wasDone = {
      for (final s in before.setupSteps)
        if (s.done) s.id,
    };
    final fresh = {
      for (final s in after.setupSteps)
        if (s.done && !wasDone.contains(s.id) && !played.contains(s.id)) s.id,
    };
    if (fresh.isEmpty) return null;
    final total = before.setupSteps.length;
    return SetupPlay(
      fresh: fresh,
      fromFraction: total == 0 ? 0 : wasDone.length / total,
      finish:
          HomeStateService.setupActive(before) &&
          SetupStepsService.isComplete(after.setupSteps),
    );
  }
}
