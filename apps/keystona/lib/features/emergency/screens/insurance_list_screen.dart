import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_emergency_insurance.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../cache/emergency_connectivity.dart';
import '../insurance_copy.dart';
import '../models/insurance_policy.dart';
import '../providers/insurance_provider.dart';
import '../services/call_launcher.dart';
import '../widgets/insurance/insurance_actions.dart';
import '../widgets/insurance/insurance_list_content.dart';
import '../widgets/insurance/insurance_list_header.dart';
import '../widgets/insurance_empty_state.dart';
import '../widgets/insurance_list_skeleton.dart';

/// InsuranceList (kit 2.36): yearly total, next renewal, one card per policy
/// and the Flood gap. Reads work offline from the cache; writes need a
/// connection.
class InsuranceListScreen extends ConsumerWidget {
  const InsuranceListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    // Watched so the provider lives (and has read connectivity) before a write
    // handler reads it; a bare read would always see the optimistic default.
    ref.watch(emergencyOnlineProvider);
    final policies = ref.watch(insurancePoliciesProvider);
    final address = ref.watch(insuranceAddressProvider).value;

    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
            child: RefreshIndicator(
              color: AuroraColors.cobalt,
              onRefresh: () =>
                  ref.read(insurancePoliciesProvider.notifier).refresh(),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      a.of(AuroraSpacing.screenPadH),
                      a.of(AuroraSpacing.screenPadTop),
                      a.of(AuroraSpacing.screenPadH),
                      0,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: InsuranceListHeader(
                        eyebrow: InsuranceCopy.eyebrow(
                          address: address,
                          count: policies.value?.length ?? 0,
                        ),
                        onBack: () => _back(context),
                        onAdd: () => context.push(AppRoutes.emergencyInsuranceAdd),
                      ),
                    ),
                  ),
                  ..._body(context, ref, policies, a),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _body(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<InsurancePolicy>> policies,
    AuroraScale a,
  ) {
    final inset = EdgeInsets.fromLTRB(
      a.of(AuroraSpacing.screenPadH),
      a.of(AuroraInsurance.blockGap),
      a.of(AuroraSpacing.screenPadH),
      a.of(AuroraSpacing.screenPadBottom),
    );
    final list = policies.value;
    if (list != null && list.isNotEmpty) {
      return [
        SliverPadding(
          padding: inset,
          sliver: SliverToBoxAdapter(
            child: InsuranceListContent(
              policies: list,
              now: DateTime.now(),
              onOpen: (p) => _edit(context, p),
              onMenu: (p) => _menu(context, ref, p),
              onClaims: (phone) => _call(context, phone),
              onPdf: (id) => context.push(
                AppRoutes.documentDetail.replaceFirst(':documentId', id),
              ),
              onAddFlood: () => context.push(
                AppRoutes.emergencyInsuranceAdd,
                extra: 'flood',
              ),
            ),
          ),
        ),
      ];
    }
    if (list != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: InsuranceEmptyState(
            onAdd: () => context.push(AppRoutes.emergencyInsuranceAdd),
          ),
        ),
      ];
    }
    if (policies.hasError) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: ErrorView(
            message: InsuranceCopy.loadError,
            onRetry: () => ref.invalidate(insurancePoliciesProvider),
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: inset,
        sliver: const SliverToBoxAdapter(child: InsuranceListSkeleton()),
      ),
    ];
  }

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.emergency);
    }
  }

  void _edit(BuildContext context, InsurancePolicy policy) => context.push(
        AppRoutes.emergencyInsuranceEdit.replaceFirst(':policyId', policy.id),
        extra: policy,
      );

  Future<void> _menu(
    BuildContext context,
    WidgetRef ref,
    InsurancePolicy policy,
  ) async {
    final choice = await AuroraSheet.actionSheet(
      context,
      title: InsuranceCopy.kindName(policy.policyType),
      actions: const [
        AuroraSheetAction(label: InsuranceCopy.menuEdit, icon: Icons.edit_outlined),
        AuroraSheetAction(
          label: InsuranceCopy.menuDelete,
          icon: Icons.delete_outline,
          destructive: true,
        ),
      ],
    );
    if (!context.mounted) return;
    if (choice == 0) _edit(context, policy);
    if (choice == 1) await InsuranceActions.deleteWithUndo(context, ref, policy);
  }

  Future<void> _call(BuildContext context, String phone) async {
    final ok = await CallLauncher.dial(phone);
    if (!ok && context.mounted) {
      SnackbarService.showError(context, InsuranceCopy.callFailed);
    }
  }
}
