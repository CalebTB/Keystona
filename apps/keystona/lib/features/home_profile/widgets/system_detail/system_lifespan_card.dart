import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_home_shared.dart';
import '../../home_year_built_copy.dart';
import '../../lifespan/lifespan_reading.dart';
import '../../models/system.dart';
import '../../models/system_reading.dart';
import '../../systems_copy.dart';
import '../shared/item_lifespan_card.dart';

/// The LIFESPAN card for a system: age, bar, "INSTALLED MAR 2021" and the
/// closing sentence with the years left in bold.
class SystemLifespanCard extends StatelessWidget {
  const SystemLifespanCard({
    super.key,
    required this.system,
    this.yearBuilt,
    this.now,
  });

  final HomeSystem system;

  /// The property's year built: the estimate when there is no install date.
  final int? yearBuilt;

  /// Injectable clock for tests.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final today = now ?? DateTime.now();
    final LifespanReading reading = system.reading(
      now: today,
      yearBuilt: yearBuilt,
    );
    final installed = system.installedOn;
    final parts = SystemsCopy.lifespanBody(
      reading: reading,
      cost: system.estimatedReplacementCost,
      now: today.year,
    );
    return ItemLifespanCard(
      reading: reading,
      startLabel: installed != null
          ? SystemsCopy.installedOn(installed)
          : reading.isEstimated
          ? HomeYearBuiltCopy.startLabel(reading.startYear!)
          : null,
      body: TextSpan(
        children: [
          if (reading.isEstimated)
            const TextSpan(text: HomeYearBuiltCopy.bodyLead),
          TextSpan(text: parts.before),
          if (parts.bold.isNotEmpty)
            TextSpan(
              text: parts.bold,
              style: AuroraHomeType.lifespanBody.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          if (parts.after.isNotEmpty) TextSpan(text: parts.after),
        ],
      ),
    );
  }
}
