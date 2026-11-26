import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_report_c.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/widgets/error_view.dart';
import '../../home_profile/providers/home_profile_provider.dart';
import '../models/report_config.dart';
import '../providers/report_preview_provider.dart';
import '../providers/report_providers.dart';
import '../report_copy.dart';
import '../report_share_copy.dart';
import '../services/report_presets.dart';
import '../widgets/preview/report_preview_bottom_bar.dart';
import '../widgets/preview/report_preview_pages.dart';
import '../widgets/preview/report_preview_skeleton.dart';
import '../widgets/preview/report_preview_top_bar.dart';
import '../widgets/share/report_share_sheet.dart';

/// Home History Report preview (kit ReportPreview 6.13). Shows the exact PDF
/// that gets shared, page by page. Route `AppRoutes.reportPreview`; the
/// builder pushes it with the chosen `ReportConfig` as `extra`. Without one
/// (deep link, restart) it falls back to the preset of the active report.
class ReportPreviewScreen extends ConsumerWidget {
  const ReportPreviewScreen({super.key, this.config, this.propertyId});

  /// Overrides the route extra (tests).
  final ReportConfig? config;

  /// Overrides the Home profile's property (tests).
  final String? propertyId;

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.reportBuilder);
    }
  }

  ReportConfig? _extra(BuildContext context) {
    if (config != null) return config;
    try {
      final extra = GoRouterState.of(context).extra;
      return extra is ReportConfig ? extra : null;
    } on Object {
      return null; // not under a router (tests): fall back to the preset
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = propertyId ?? ref.watch(homeProfileProvider).value?.property.id;
    final chosen = _extra(context);
    return Scaffold(
      backgroundColor: AuroraReportC.previewDesk,
      body: id == null
          ? _Frame(
              onEdit: () => _back(context),
              child: const ReportPreviewSkeleton(),
            )
          : _WithConfig(
              propertyId: id,
              config: chosen,
              onBack: () => _back(context),
            ),
    );
  }
}

/// Resolves the config (route extra, else the active report's preset).
class _WithConfig extends ConsumerWidget {
  const _WithConfig({
    required this.propertyId,
    required this.config,
    required this.onBack,
  });

  final String propertyId;
  final ReportConfig? config;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var resolved = config;
    if (resolved == null) {
      final active = ref.watch(activeHomeReportProvider(propertyId));
      if (active.isLoading) {
        return _Frame(onEdit: onBack, child: const ReportPreviewSkeleton());
      }
      resolved = ReportPresets.forPurpose(
        active.value?.purpose ?? ReportPurpose.sell,
      );
    }
    return _Rendered(propertyId: propertyId, config: resolved, onBack: onBack);
  }
}

class _Rendered extends ConsumerWidget {
  const _Rendered({
    required this.propertyId,
    required this.config,
    required this.onBack,
  });

  final String propertyId;
  final ReportConfig config;
  final VoidCallback onBack;

  static String _purposeLabel(ReportPurpose p) => switch (p) {
    ReportPurpose.sell => ReportCopy.purposeSellLabel,
    ReportPurpose.insurance => ReportCopy.purposeInsuranceLabel,
    ReportPurpose.refi => ReportCopy.purposeRefiLabel,
    ReportPurpose.me => ReportCopy.purposeMeLabel,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = reportPreviewProvider(propertyId, config);
    final preview = ref.watch(provider);
    final data = preview.value;
    return _Frame(
      onEdit: onBack,
      subtitle: data == null
          ? null
          : ReportShareCopy.previewSubtitle(
              _purposeLabel(config.purpose),
              data.pages,
            ),
      onShare: data == null
          ? null
          : () => ReportShareSheet.show(
              context,
              propertyId: propertyId,
              config: config,
            ),
      child: data == null && preview.hasError
          ? ErrorView(
              title: ReportShareCopy.previewErrorTitle,
              message: ReportShareCopy.previewErrorBody,
              retryLabel: ReportCopy.retry,
              onRetry: () => ref.invalidate(provider),
            )
          : AuroraSkeletonSwitcher(
              loading: data == null,
              skeleton: const ReportPreviewSkeleton(),
              child: data == null
                  ? const SizedBox.shrink()
                  : AuroraRevealItem(
                      index: 0,
                      child: ReportPreviewPages(
                        images: data.images,
                        onRefresh: () async {
                          ref.invalidate(provider);
                          await ref.read(provider.future);
                        },
                      ),
                    ),
            ),
    );
  }
}

/// Top bar, body and bottom bar.
class _Frame extends StatelessWidget {
  const _Frame({
    required this.onEdit,
    required this.child,
    this.subtitle,
    this.onShare,
  });

  final VoidCallback onEdit;
  final Widget child;
  final String? subtitle;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ReportPreviewTopBar(subtitle: subtitle, onEdit: onEdit),
      Expanded(child: child),
      ReportPreviewBottomBar(onChange: onEdit, onShare: onShare),
    ],
  );
}
