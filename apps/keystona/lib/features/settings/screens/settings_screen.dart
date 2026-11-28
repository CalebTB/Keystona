import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/offline_copy.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../../services/providers/service_providers.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home_profile/providers/home_profile_provider.dart';
import '../../subscription/providers/subscription_repository_provider.dart';
import '../hub_format.dart';
import '../models/account_summary.dart';
import '../models/plan_usage.dart';
import '../providers/account_repository_provider.dart';
import '../providers/settings_actions.dart';
import '../providers/settings_identity_provider.dart';
import '../settings_copy.dart';
import '../widgets/delete/show_delete_account_dialog.dart';
import '../widgets/hub/hub_account_card.dart';
import '../widgets/hub/hub_footer.dart';
import '../widgets/hub/hub_load_failed.dart';
import '../widgets/hub/hub_premium_card.dart';
import '../widgets/hub/hub_skeleton.dart';
import '../widgets/hub/settings_page.dart';
import '../widgets/hub/settings_page_header.dart';
import '../widgets/hub/settings_pill.dart';
import '../widgets/hub/settings_row.dart';
import '../widgets/hub/settings_section.dart';
import '../../../core/widgets/aurora/aurora_loader.dart';

/// Settings tab (kit: SettingsHub): account card, Premium card for free users,
/// and the Home, App, Subscription, Data and Support groups.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _restoring = false;

  Future<void> _refresh() async {
    ref.invalidate(homeProfileProvider);
    ref.invalidate(accountSummaryProvider);
    try {
      await ref.read(accountSummaryProvider.future);
    } catch (_) {}
  }

  Future<void> _restore() async {
    if (_restoring) return;
    setState(() => _restoring = true);
    final outcome = await restorePurchases(
      ref.read(subscriptionRepositoryProvider),
    );
    if (!mounted) return;
    setState(() => _restoring = false);
    switch (outcome) {
      case RestoreOutcome.restored:
        SnackbarService.showSuccess(context, SettingsHubCopy.restored);
      case RestoreOutcome.nothing:
        SnackbarService.showInfo(context, SettingsHubCopy.nothingToRestore);
      case RestoreOutcome.failed:
        SnackbarService.showError(context, SettingsHubCopy.restoreFailed);
    }
  }

  Future<void> _contact() async {
    final opened = await ref.read(mailAppLauncherProvider)();
    if (!opened && mounted) {
      SnackbarService.showInfo(context, SettingsHubCopy.noMailApp);
    }
  }

  Future<void> _logOut() => ref.read(authServiceProvider).signOut();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final identity = ref.watch(profileIdentityProvider);
    final name = ref.watch(profileNameProvider);
    final address = ref.watch(hubAddressProvider);
    final homeLoading = address == null && ref.watch(hubHomeLoadingProvider);
    final summary = ref.watch(accountSummaryProvider);
    final store = ref.watch(subscriptionStateProvider).value;
    final isPremium =
        ref.watch(isPremiumProvider) || (store?.isPremium ?? false);
    final data = summary.value;
    final isTrial =
        (store?.isTrial ?? false) || data?.subscriptionPeriod == 'trial';
    final version = ref.watch(appVersionProvider).value;
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));

    final page = SettingsPage(
      onRefresh: _refresh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SettingsPageHeader(
            eyebrow: SettingsCopy.brand,
            title: SettingsCopy.title,
          ),
          gap,
          HubAccountCard(
            initial: HubFormat.initial(name),
            name: name,
            email: identity.email,
            ownerLine: SettingsHubCopy.owner(address),
            onTap: () => context.push(AppRoutes.settingsProfile),
          ),
          if (!isPremium) ...[gap, _premiumSlot(summary)],
          gap,
          SettingsSection(
            title: SettingsCopy.sectionHome,
            rows: [
              if (homeLoading)
                const HubRowSkeleton()
              else
                SettingsRow(
                  icon: CupertinoIcons.house,
                  title: address ?? SettingsHubCopy.rowHome,
                  value: HubFormat.built(data?.yearBuilt),
                  onTap: () => context.push(AppRoutes.homeProfile),
                ),
              SettingsRow(
                icon: CupertinoIcons.bell,
                title: SettingsCopy.rowReminders,
                value: data == null
                    ? null
                    : SettingsCopy.remindersOff(data.remindersOffCount),
                onTap: () => context.push(AppRoutes.settingsReminders),
              ),
            ],
          ),
          gap,
          // note: the Notifications row (AppRoutes.settingsNotifications) is
          // hidden until Sprint 8 adds a preferences table; its toggles are
          // not saved yet. The screen and route stay.
          SettingsSection(
            title: SettingsCopy.sectionSubscription,
            rows: [
              SettingsRow(
                icon: CupertinoIcons.creditcard,
                title: SettingsCopy.rowPlan,
                value: HubFormat.plan(isPremium: isPremium, isTrial: isTrial),
                onTap: () => context.push(AppRoutes.settingsPlan),
              ),
              SettingsRow(
                icon: CupertinoIcons.arrow_2_circlepath,
                title: SettingsCopy.rowRestore,
                trailing: _restoring
                    ? const AuroraLoader(size: AuroraSizes.spinner)
                    : null,
                onTap: _restore,
              ),
            ],
          ),
          gap,
          SettingsSection(
            title: SettingsCopy.sectionData,
            rows: [
              SettingsRow(
                icon: CupertinoIcons.arrow_down_doc,
                title: SettingsCopy.rowExport,
                trailing: isPremium
                    ? null
                    : const SettingsPill(
                        label: SettingsCopy.premiumPill,
                        color: AuroraColors.coral,
                        icon: CupertinoIcons.lock,
                      ),
                onTap: () => context.push(AppRoutes.settingsExport),
              ),
              SettingsRow(
                icon: CupertinoIcons.archivebox,
                title: SettingsCopy.rowStorage,
                value: data == null ? null : HubFormat.storage(data),
              ),
            ],
          ),
          gap,
          SettingsSection(
            title: SettingsCopy.sectionSupport,
            rows: [
              SettingsRow(
                icon: CupertinoIcons.question_circle,
                title: SettingsCopy.rowHelp,
                onTap: () => context.push(AppRoutes.settingsHelp),
              ),
              SettingsRow(
                icon: CupertinoIcons.mail,
                title: SettingsCopy.rowContact,
                value: SettingsHubCopy.rowContactValue,
                onTap: _contact,
              ),
              SettingsRow(
                icon: CupertinoIcons.doc_text,
                title: SettingsCopy.rowTerms,
                onTap: () => openExternal(AuthLegalLinks.terms),
              ),
            ],
          ),
          gap,
          HubFooter(
            versionLine: SettingsHubCopy.footer(version),
            onLogOut: _logOut,
            onDelete: () => showDeleteAccountDialog(context),
          ),
          // Debug builds only: dev switches and the motion gallery.
          if (kDebugMode) ...[
            gap,
            SettingsSection(
              title: 'DEVELOPER',
              rows: [
                SettingsRow(
                  icon: CupertinoIcons.hammer,
                  title: 'Developer',
                  value: 'Debug build',
                  onTap: () => context.push(AppRoutes.dev),
                ),
              ],
            ),
          ],
        ],
      ),
    );
    return CupertinoPageScaffold(
      backgroundColor: AuroraColors.paper,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const OfflineBanner(detail: OfflineCopy.settings),
            Expanded(child: page),
          ],
        ),
      ),
    );
  }

  Widget _premiumSlot(AsyncValue<AccountSummary> summary) {
    final s = summary.value;
    if (summary.hasError && s == null) {
      return HubLoadFailed(
        onRetry: () => ref.invalidate(accountSummaryProvider),
      );
    }
    return AuroraSkeletonSwitcher(
      loading: s == null,
      skeleton: const HubPremiumSkeleton(),
      child: s == null
          ? const SizedBox.shrink()
          : AuroraRevealItem(
              index: 0,
              child: HubPremiumCard(
                documents: PlanUsage.documents(s),
                onTap: () => context.push(AppRoutes.settingsPremium),
              ),
            ),
    );
  }
}
