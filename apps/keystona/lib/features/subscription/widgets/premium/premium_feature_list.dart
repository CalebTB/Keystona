import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_subscription.dart';
import '../../subscription_copy.dart';

class _Feature {
  const _Feature(this.icon, this.title, this.body);

  final IconData icon;
  final String title;
  final String body;
}

/// The five things Premium adds (kit copy, exact).
class PremiumFeatureList extends StatelessWidget {
  const PremiumFeatureList({super.key});

  static const List<_Feature> _features = [
    _Feature(
      Icons.all_inclusive_rounded,
      'Unlimited everything',
      'Documents, projects and contacts — no caps.',
    ),
    _Feature(
      Icons.document_scanner_outlined,
      'Smart scan',
      'Point at a label or receipt; we fill in the details.',
    ),
    _Feature(
      Icons.assignment_outlined,
      'Home History Report',
      'Your home’s whole record as a PDF — for buyers, insurers, appraisers.',
    ),
    _Feature(
      Icons.warning_amber_rounded,
      'Recall watch',
      'We check your appliances’ model numbers against recalls.',
    ),
    _Feature(
      Icons.cloud_outlined,
      'Weather heads-ups',
      'Freeze, storm and heat warnings with what to do first.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Semantics(
      container: true,
      label: SubscriptionCopy.premiumFeaturesSemantics,
      child: Column(
        spacing: a.of(AuroraSpacing.space7),
        children: [for (final f in _features) _FeatureRow(feature: f)],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.feature});

  final _Feature feature;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: a.of(AuroraSpacing.space5),
      children: [
        Container(
          constraints: BoxConstraints(
            minWidth: a.of(AuroraSubSizes.featureTile),
            minHeight: a.of(AuroraSubSizes.featureTile),
          ),
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.tile,
            border: Border.all(
              color: AuroraColors.coral,
              width: AuroraBorders.emphasis,
            ),
          ),
          child: ExcludeSemantics(
            child: Icon(
              feature.icon,
              size: a.of(AuroraSubSizes.featureGlyph),
              color: AuroraColors.coral,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: a.of(AuroraSpacing.space1),
            children: [
              Text(feature.title, style: AuroraSubType.featureTitle),
              Text(feature.body, style: AuroraSubType.featureBody),
            ],
          ),
        ),
      ],
    );
  }
}
