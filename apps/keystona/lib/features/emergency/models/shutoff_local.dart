import 'package:freezed_annotation/freezed_annotation.dart';

part 'shutoff_local.freezed.dart';
part 'shutoff_local.g.dart';

/// A local shutoff (fixture valve) under a main utility shutoff.
@freezed
abstract class ShutoffLocal with _$ShutoffLocal {
  const factory ShutoffLocal({
    required String id,
    required String shutoffId,
    required String propertyId,
    required String userId,
    required String label,
    required String locationDescription,

    /// 'oval', 'lever' or 'wheel'.
    String? handleType,
    String? turnDirection,
    String? notes,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ShutoffLocal;

  factory ShutoffLocal.fromJson(Map<String, dynamic> json) =>
      _$ShutoffLocalFromJson(json);
}

/// Allowed [ShutoffLocal.handleType] values.
abstract final class ShutoffHandleTypes {
  static const oval = 'oval';
  static const lever = 'lever';
  static const wheel = 'wheel';
  static const all = [oval, lever, wheel];
}
