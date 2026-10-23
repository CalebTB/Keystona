import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/error_view.dart';
import '../../home_profile/widgets/home_common/home_page_frame.dart';
import '../models/shutoff_detail.dart';
import '../providers/shutoff_detail_provider.dart';
import '../shutoff_copy.dart';
import '../widgets/emergency_dialer.dart';
import '../widgets/shutoff/shutoff_detail_body.dart';
import '../widgets/shutoff/shutoff_not_set_up.dart';
import '../widgets/shutoff/shutoff_top_bar.dart';
import '../widgets/shutoff_detail_skeleton.dart';
import '../widgets/shutoff_setup/shutoff_local_sheet.dart';
import '../widgets/shutoff_setup/shutoff_setup_sheet.dart';

/// The Water, Gas or Electrical shutoff page (kit ShutoffWater, ShutoffGas,
/// ShutoffElectric) at `/emergency/shutoffs/:type`. Edit opens the Setup
/// sheet; the water page also opens the Local sheet.
class ShutoffDetailScreen extends ConsumerWidget {
  const ShutoffDetailScreen({super.key, required this.utilityType});

  final String utilityType;

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.emergency);
    }
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(shutoffContactsProvider)
      ..invalidate(shutoffDetailProvider(utilityType));
    await ref.read(shutoffDetailProvider(utilityType).future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final detail = ref.watch(shutoffDetailProvider(utilityType));
    final contacts = ref.watch(shutoffContactsProvider).value ?? const [];
    final gap = SizedBox(height: a.of(AuroraSpacing.space3));

    Widget frame(Widget child, {bool canEdit = false, bool refresh = true}) =>
        HomePageFrame(
          onRefresh: refresh ? () => _refresh(ref) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ShutoffTopBar(
                onBack: () => _back(context),
                onEdit: canEdit
                    ? () => ShutoffSetupSheet.open(context, ref, utilityType)
                    : null,
              ),
              gap,
              child,
            ],
          ),
        );

    return detail.when(
      loading: () => frame(const ShutoffDetailSkeleton(), refresh: false),
      error: (_, _) => Scaffold(
        body: SafeArea(
          child: ErrorView(
            message: ShutoffCopy.errorMessage,
            onRetry: () => ref.invalidate(shutoffDetailProvider(utilityType)),
          ),
        ),
      ),
      data: (ShutoffDetail? data) => data == null
          ? frame(
              ShutoffNotSetUp(
                utilityType: utilityType,
                onSetUp: () =>
                    ShutoffSetupSheet.open(context, ref, utilityType),
              ),
            )
          : frame(
              ShutoffDetailBody(
                detail: data,
                contacts: contacts,
                onCall911: () => EmergencyDialer.call911(context),
                onCall: (phone) => EmergencyDialer.dial(context, phone),
                onAddLocal: () => ShutoffLocalSheet.open(context, ref, data),
                onOpenLocal: (local) => ShutoffLocalSheet.open(
                  context,
                  ref,
                  data,
                  existing: local,
                ),
              ),
              canEdit: true,
            ),
    );
  }
}
