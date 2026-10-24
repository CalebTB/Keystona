// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'project_trip.freezed.dart';
part 'project_trip.g.dart';

/// One store run ("JUN 14 · VALLEY LUMBER"). The receipt belongs to the trip,
/// not to its lines.
@freezed
abstract class ProjectTrip with _$ProjectTrip {
  const factory ProjectTrip({
    required String id,
    required String projectId,
    required String userId,
    required String vendor,
    required DateTime purchasedOn,
    String? receiptDocumentId,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ProjectTrip;

  factory ProjectTrip.fromJson(Map<String, dynamic> json) =>
      _$ProjectTripFromJson(json);
}
