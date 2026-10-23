import '../models/shutoff_local.dart';
import 'shutoff_values.dart';

/// What the Local sheet edits: valid when CONTROL and WHERE are filled.
class ShutoffLocalValues {
  const ShutoffLocalValues({
    this.label = '',
    this.where = '',
    this.handle = ShutoffHandleTypes.oval,
    this.turn = ShutoffValues.turnClockwise,
    this.notes = '',
  });

  factory ShutoffLocalValues.from(ShutoffLocal? existing) {
    if (existing == null) return const ShutoffLocalValues();
    return ShutoffLocalValues(
      label: existing.label,
      where: existing.locationDescription,
      handle: existing.handleType,
      turn: existing.turnDirection,
      notes: existing.notes ?? '',
    );
  }

  final String label;
  final String where;
  final String? handle;
  final String? turn;
  final String notes;

  bool get isValid => label.trim().isNotEmpty && where.trim().isNotEmpty;

  /// Column map for `updateLocalShutoff`.
  Map<String, dynamic> toMap() => {
        'label': label.trim(),
        'location_description': where.trim(),
        'handle_type': handle,
        'turn_direction': turn,
        'notes': notes.trim().isEmpty ? null : notes.trim(),
      };
}
