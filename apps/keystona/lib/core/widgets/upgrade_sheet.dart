import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/subscription/models/subscription_state.dart';
import '../../features/subscription/providers/subscription_repository_provider.dart';
import '../../features/subscription/services/paywall_text.dart';
import '../../features/subscription/services/upgrade_throttle.dart';
import '../../features/subscription/subscription_copy.dart';
import '../router/app_router.dart';
import '../theme/aurora_colors.dart';
import '../theme/aurora_radius.dart';
import '../theme/aurora_scale.dart';
import '../theme/aurora_sizes.dart';
import '../theme/aurora_spacing.dart';
import '../theme/aurora_subscription.dart';
import '../theme/aurora_typography.dart';
import 'aurora/aurora_button.dart';
import 'aurora/aurora_chip.dart';
import 'aurora/aurora_pressable.dart';

/// A row in the sheet's optional list (kit TierLimit: the projects that fill
/// the free slots).
class UpgradeSheetItem {
  const UpgradeSheetItem({
    required this.title,
    this.meta,
    this.warn = false,
    this.onTap,
  });

  final String title;

  /// Mono line under the title, upper case.
  final String? meta;

  /// Draws [meta] in amber.
  final bool warn;

  /// Runs after the sheet closes; null shows a plain row without a chevron.
  final VoidCallback? onTap;
}

/// What one gate says when a free user hits it (kit: TierLimit).
class UpgradeSheetConfig {
  const UpgradeSheetConfig({
    required this.eyebrow,
    required this.headline,
    required this.body,
    required this.ctaLabel,
    required this.triggerKey,
    this.items = const [],
  });

  /// Coral pill, upper case: `FREE PLAN · 2 OF 2 PROJECTS`.
  final String eyebrow;
  final String headline;
  final String body;

  /// Coral button label: `Unlimited projects with Premium`.
  final String ctaLabel;

  /// Names the gate for the dismissal throttle.
  final String triggerKey;

  /// Rows shown between the body and the button; usually supplied at
  /// [UpgradeSheet.show] time because they are the user's own data.
  final List<UpgradeSheetItem> items;
}

/// The "you've reached the free plan's limit" sheet.
///
/// Call via [UpgradeSheet.show]. It stays quiet for a week after the user has
/// dismissed the same gate three times ([UpgradeThrottle]). The button opens
/// the paywall.
class UpgradeSheet extends ConsumerWidget {
  const UpgradeSheet._({required this.config, required this.items});

  final UpgradeSheetConfig config;
  final List<UpgradeSheetItem> items;

  /// Presents the sheet unless this gate is being throttled. Resolves when
  /// the sheet closes (or at once when it is throttled).
  static Future<void> show(
    BuildContext context, {
    required UpgradeSheetConfig config,
    List<UpgradeSheetItem>? items,
  }) async {
    final throttle = UpgradeThrottle(await SharedPreferences.getInstance());
    if (!throttle.allows(config.triggerKey)) return;
    if (!context.mounted) return;
    final upgraded = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AuroraColors.paper,
      barrierColor: AuroraColors.scrim,
      shape: const RoundedRectangleBorder(borderRadius: AuroraRadius.sheetTop),
      builder: (_) =>
          UpgradeSheet._(config: config, items: items ?? config.items),
    );
    if (upgraded != true) await throttle.recordDismissal(config.triggerKey);
  }

  void _upgrade(BuildContext context) {
    // The router is captured first: this sheet's context is gone after pop.
    final router = GoRouter.of(context);
    Navigator.of(context).pop(true);
    router.push(AppRoutes.settingsPremium);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final offer =
        ref.watch(paywallOfferProvider).value ?? PaywallOffer.unavailable;
    final fine = PaywallText.sheetFinePrint(offer);
    return SafeArea(
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                a.of(AuroraSpacing.space8),
                a.of(AuroraSpacing.space3),
                a.of(AuroraSpacing.space8),
                a.of(AuroraSpacing.space9),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: a.of(AuroraSpacing.space7),
                children: [
                  const _Grabber(),
                  _Message(config: config),
                  if (items.isNotEmpty) _ItemList(items: items),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: a.of(AuroraSpacing.space3),
                    children: [
                      PrimaryButton(
                        label: config.ctaLabel,
                        tone: AuroraButtonTone.coral,
                        large: true,
                        expand: true,
                        onPressed: () => _upgrade(context),
                      ),
                      if (fine != null)
                        Text(
                          fine,
                          textAlign: TextAlign.center,
                          style: AuroraType.helper,
                        ),
                      _NotNow(onTap: () => Navigator.of(context).pop(false)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Center(
      child: Container(
        width: a.of(AuroraSizes.grabberWidth),
        height: a.of(AuroraSizes.grabberHeight),
        decoration: const BoxDecoration(
          color: AuroraColors.inkBorderStrong,
          borderRadius: AuroraRadius.bar,
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.config});

  final UpgradeSheetConfig config;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: a.of(AuroraSpacing.space3),
      children: [
        StatusChip(
          label: config.eyebrow,
          background: AuroraColors.paper,
          foreground: AuroraColors.coralDeep,
          borderColor: AuroraColors.coral,
        ),
        Text(config.headline, style: AuroraSubType.sheetHeadline),
        Text(config.body, style: AuroraSubType.sheetBody),
      ],
    );
  }
}

class _ItemList extends StatelessWidget {
  const _ItemList({required this.items});

  final List<UpgradeSheetItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      foregroundDecoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorderStrong,
          width: AuroraBorders.regular,
        ),
      ),
      child: ClipRRect(
        borderRadius: AuroraRadius.xl,
        child: Column(
          children: [
            for (var i = 0; i < items.length; i++)
              _ItemRow(item: items[i], first: i == 0),
          ],
        ),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, required this.first});

  final UpgradeSheetItem item;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final tap = item.onTap;
    return AuroraPressable(
      onTap: tap == null
          ? null
          : () {
              Navigator.of(context).pop(false);
              tap();
            },
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraSubSizes.itemRowMin),
        ),
        padding: a.symmetric(
          horizontal: AuroraSpacing.space6,
          vertical: AuroraSpacing.space4,
        ),
        decoration: BoxDecoration(
          border: first
              ? null
              : Border(
                  top: BorderSide(
                    color: AuroraColors.inkBorder,
                    width: AuroraBorders.hairline,
                  ),
                ),
        ),
        child: Row(
          spacing: a.of(AuroraSpacing.space5),
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: a.of(AuroraSpacing.space1),
                children: [
                  Text(item.title, style: AuroraSubType.itemTitle),
                  if (item.meta != null)
                    Text(
                      item.meta!,
                      style: AuroraType.meta.copyWith(
                        color: item.warn
                            ? AuroraColors.amberDeep
                            : AuroraColors.inkSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (tap != null)
              Icon(
                Icons.chevron_right_rounded,
                size: a.of(AuroraSubSizes.itemChevron),
                color: AuroraColors.inkPlaceholder,
              ),
          ],
        ),
      ),
    );
  }
}

class _NotNow extends StatelessWidget {
  const _NotNow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: SubscriptionCopy.notNow,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraSizes.minTouch),
        ),
        child: Center(
          child: Text(
            SubscriptionCopy.notNow,
            style: AuroraType.button.copyWith(color: AuroraColors.inkBody),
          ),
        ),
      ),
    );
  }
}
