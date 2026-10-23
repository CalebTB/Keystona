import '../models/breaker_entry.dart';
import '../models/utility_shutoff.dart';
import 'shutoff_values.dart';

/// What the Setup sheet edits, as plain Dart: validity and the map the
/// repository saves. Fields that do not apply to [type] are never written.
class ShutoffFormValues {
  const ShutoffFormValues({
    required this.type,
    this.where = '',
    this.valve = ShutoffValues.valveLever,
    this.turn = ShutoffValues.turnClockwise,
    this.tools = '',
    this.notes = '',
    this.companyName = '',
    this.companyPhone = '',
    this.mainAmps = '',
    this.mainWhere = '',
    this.breakers = const [],
  });

  /// Starts from [existing], or from the kit defaults (Lever, Clockwise).
  factory ShutoffFormValues.from(String type, UtilityShutoff? existing) {
    if (existing == null) return ShutoffFormValues(type: type);
    return ShutoffFormValues(
      type: type,
      where: existing.locationDescription,
      valve: existing.valveType,
      turn: existing.turnDirection,
      tools: existing.toolsRequired.join(toolsSeparator),
      notes: existing.specialInstructions ?? '',
      companyName: existing.companyName ?? '',
      companyPhone: existing.companyPhone ?? existing.gasCompanyPhone ?? '',
      mainAmps: existing.mainBreakerAmperage?.toString() ?? '',
      mainWhere: existing.mainBreakerLocation ?? '',
      breakers: existing.breakers,
    );
  }

  /// Joins and splits the single tools line.
  static const toolsSeparator = ', ';

  /// A phone number needs at least this many digits.
  static const minPhoneDigits = 7;

  final String type;
  final String where;
  final String? valve;
  final String? turn;
  final String tools;
  final String notes;
  final String companyName;
  final String companyPhone;
  final String mainAmps;
  final String mainWhere;
  final List<BreakerEntry> breakers;

  bool get isElectrical => type == 'electrical';
  bool get hasCompany => type != 'water';

  int? get ampsValue => int.tryParse(mainAmps.trim());

  bool get ampsOk => mainAmps.trim().isEmpty || (ampsValue ?? 0) > 0;

  bool get phoneOk {
    final phone = companyPhone.trim();
    if (phone.isEmpty) return true;
    return phone.replaceAll(RegExp(r'[^0-9]'), '').length >= minPhoneDigits;
  }

  /// The Save button enables when WHERE IS IT is filled and the optional
  /// fields that were typed make sense.
  bool get isValid => where.trim().isNotEmpty && ampsOk && phoneOk;

  List<String> get toolsList => tools
      .split(RegExp(r'[,\n]'))
      .map((t) => t.trim())
      .where((t) => t.isNotEmpty)
      .toList();

  Map<String, dynamic> toMap() => {
        'utility_type': type,
        'location_description': where.trim(),
        'special_instructions': _orNull(notes),
        if (!isElectrical) ...{
          'valve_type': valve,
          'turn_direction': turn,
          'tools_required': toolsList,
        },
        if (hasCompany) ...{
          'company_name': _orNull(companyName),
          'company_phone': _orNull(companyPhone),
        },
        if (isElectrical) ...{
          'main_breaker_amperage': ampsValue,
          'main_breaker_location': _orNull(mainWhere),
          'circuit_directory': [
            for (final b in breakers)
              if (b.number.trim().isNotEmpty) b.toJson(),
          ],
        },
      };

  static String? _orNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
