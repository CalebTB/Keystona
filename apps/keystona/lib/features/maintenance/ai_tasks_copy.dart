import '../../core/widgets/upgrade_sheet.dart';

/// Copy for the AI reminder suggestions offered after adding a system or
/// appliance. Premium only (Caleb, 2026-11-19). The kit draws no tier sheet
/// for this gate, so the words below are invented.
abstract final class AiTasksCopy {
  /// Free plan gate shown instead of the suggestions.
  static const UpgradeSheetConfig gate = UpgradeSheetConfig(
    eyebrow: 'PREMIUM · SMART REMINDERS',
    headline: 'Get reminders made for this model',
    body:
        'Premium suggests the upkeep that matters for the exact make and '
        'model you add, ready to add with one tap. You can still add '
        'reminders yourself on the free plan.',
    ctaLabel: 'Get smart reminders with Premium',
    triggerKey: 'ai_item_tasks',
  );
}
