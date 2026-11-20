import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'motion_flags.g.dart';

/// The heavy animation groups a flag can drop to the Reduce Motion path for a
/// device class that janks (spec §1.3).
enum MotionGroup { arch, blur, recap, chart, stagger }

/// Where the kill-switch flags come from.
///
/// There is no remote flag system yet, so the default is [AllOnMotionFlags].
/// A remote source implements this and overrides [motionFlagsProvider]. If
/// flags are unreachable, animations stay on: the off path is only a fade.
abstract interface class MotionFlags {
  bool isEnabled(MotionGroup group);
}

/// Every group on. The local default until a remote source exists.
class AllOnMotionFlags implements MotionFlags {
  const AllOnMotionFlags();

  @override
  bool isEnabled(MotionGroup group) => true;
}

/// The active [MotionFlags].
@riverpod
MotionFlags motionFlags(Ref ref) => const AllOnMotionFlags();
