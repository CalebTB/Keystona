import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import 'contractor_stars.dart';

/// "How did J&R do on the rough-in?": the question, five stars and a line of
/// words under them. Only the owner sees the rating.
class ContractorRatingCard extends StatelessWidget {
  const ContractorRatingCard({
    super.key,
    required this.question,
    required this.rating,
    required this.note,
    required this.onRate,
  });

  final String question;
  final int? rating;
  final String note;
  final ValueChanged<int> onRate;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: a.all(AuroraSpacing.space7),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question, style: AuroraPeopleType.cardTitle),
          SizedBox(height: a.of(AuroraSpacing.space5)),
          ContractorStars(rating: rating, onRate: onRate),
          SizedBox(height: a.of(AuroraSpacing.space4)),
          Text(note, style: AuroraType.meta),
        ],
      ),
    );
  }
}
