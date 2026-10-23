import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/error_view.dart';
import '../../home_profile/providers/systems_provider.dart';
import '../../home_profile/widgets/home_common/home_back_link.dart';
import '../../home_profile/widgets/home_common/home_page_frame.dart';
import '../hub_copy.dart';
import '../models/emergency_hub_overview.dart';
import '../presenters/emergency_paths.dart';
import '../presenters/hub_readiness.dart';
import '../presenters/hub_sync_label.dart';
import '../providers/emergency_hub_provider.dart';
import '../providers/shutoff_detail_provider.dart';
import '../widgets/emergency_dialer.dart';
import '../widgets/emergency_hub_skeleton.dart';
import '../widgets/hub/call_911_card.dart';
import '../widgets/hub/hub_contacts_section.dart';
import '../widgets/hub/hub_empty_view.dart';
import '../widgets/hub/hub_header.dart';
import '../widgets/hub/hub_insurance_section.dart';
import '../widgets/hub/hub_shutoffs_section.dart';
import '../widgets/shutoff_setup/shutoff_setup_sheet.dart';

/// Emergency Hub (kit EmergencyHub) and its empty state (kit EmergencyEmpty):
/// one screen at [AppRoutes.emergency] that shows the Empty page until
/// something is set up. Call 911 is on every state, with or without data.
class EmergencyHubScreen extends ConsumerWidget {
  const EmergencyHubScreen({super.key});

  static void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = ref.watch(emergencyHubProvider);
    return hub.when(
      loading: () => const _HubFrame(child: EmergencyHubSkeleton()),
      error: (error, _) => _HubError(
        noProperty: error is NoEmergencyPropertyException,
        onRetry: () => ref.invalidate(emergencyHubProvider),
      ),
      data: (overview) => _HubFrame(
        onRefresh: () => ref.read(emergencyHubProvider.notifier).refresh(),
        child: _HubContent(overview: overview),
      ),
    );
  }
}

/// The page frame: back link, then [child], scrolling with pull to refresh.
class _HubFrame extends StatelessWidget {
  const _HubFrame({required this.child, this.onRefresh});

  final Widget child;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return HomePageFrame(
      onRefresh: onRefresh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: HomeBackLink(
              label: HubCopy.backLabel,
              onTap: () => EmergencyHubScreen._back(context),
            ),
          ),
          SizedBox(height: a.of(AuroraSpacing.space3)),
          child,
        ],
      ),
    );
  }
}

class _HubError extends ConsumerWidget {
  const _HubError({required this.noProperty, required this.onRetry});

  final bool noProperty;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  a.of(AuroraSpacing.screenPadH),
                  a.of(AuroraSpacing.screenPadTop),
                  a.of(AuroraSpacing.screenPadH),
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: HomeBackLink(
                        label: HubCopy.backLabel,
                        onTap: () => EmergencyHubScreen._back(context),
                      ),
                    ),
                    SizedBox(height: a.of(AuroraSpacing.space3)),
                    Call911Card(onTap: () => EmergencyDialer.call911(context)),
                  ],
                ),
              ),
            ),
            // Centers the error when short; scrolls with the card above it
            // when large text or a small phone leaves no room.
            SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorView(
                message: noProperty
                    ? HubCopy.noPropertyMessage
                    : HubCopy.errorMessage,
                onRetry: onRetry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HubContent extends ConsumerWidget {
  const _HubContent({required this.overview});

  final EmergencyHubOverview overview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final readiness = HubReadiness.of(overview);
    final address = ref.watch(propertyBriefProvider).value?.addressLine1;
    final synced =
        ref.watch(hubLastSyncedProvider).value ?? overview.lastSyncedAt;
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));

    void openShutoff(String type, {required bool isReady}) {
      if (isReady) {
        context.push(EmergencyPaths.shutoff(type));
      } else {
        ShutoffSetupSheet.open(context, ref, type);
      }
    }

    final header = readiness.isEmpty
        ? HubHeader(eyebrow: HubCopy.emptyEyebrow, subtitle: address)
        : HubHeader(
            eyebrow: HubCopy.eyebrow(
              HubSyncLabel.of(synced, now: DateTime.now()),
            ),
            subtitle: HubCopy.readySubtitle(
              address,
              readiness.ready,
              HubReadiness.total,
            ),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        gap,
        Call911Card(onTap: () => EmergencyDialer.call911(context)),
        gap,
        if (readiness.isEmpty)
          HubEmptyView(
            readiness: readiness,
            onOpen: (step) {
              final type = step.utilityType;
              if (type != null) {
                openShutoff(type, isReady: false);
              } else if (step == HubNextStep.contacts) {
                context.push(AppRoutes.emergencyContacts);
              } else {
                context.push(AppRoutes.emergencyInsurance);
              }
            },
          )
        else ...[
          HubShutoffsSection(
            overview: overview,
            ready: readiness.shutoffsReady,
            onOpen: openShutoff,
          ),
          gap,
          HubContactsSection(
            pinned: overview.favoriteContacts,
            total: overview.totalContactCount,
            onSeeAll: () => context.push(AppRoutes.emergencyContacts),
            onOpen: (c) => context.push(EmergencyPaths.contact(c.id)),
            onCall: (c) => EmergencyDialer.dial(context, c.phonePrimary),
          ),
          gap,
          HubInsuranceSection(
            policies: overview.policies,
            onOpen: () => context.push(AppRoutes.emergencyInsurance),
            onCall: (phone) => EmergencyDialer.dial(context, phone),
          ),
        ],
      ],
    );
  }
}
