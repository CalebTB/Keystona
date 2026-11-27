import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_docs_c.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_resort_list.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../docs_copy.dart';
import '../models/docs_expiry.dart';
import '../models/document_renewal.dart';
import '../models/expiring_document.dart';
import '../models/expiring_groups.dart';
import '../providers/expiring_documents_provider.dart';
import '../widgets/expiring/expiring_empty_range.dart';
import '../widgets/expiring/expiring_ended_section.dart';
import '../widgets/expiring/expiring_group_section.dart';
import '../widgets/expiring/expiring_range_tabs.dart';
import '../widgets/expiring/expiring_skeleton.dart';
import '../widgets/shared/docs_back_link.dart';
import '../widgets/docs_scroll_page.dart';

/// Everything with an end date, by urgency: next 30 days, next 90, later,
/// then what already ended. Route: `/documents/expiring`.
class DocumentsExpiringScreen extends ConsumerStatefulWidget {
  const DocumentsExpiringScreen({super.key});

  @override
  ConsumerState<DocumentsExpiringScreen> createState() =>
      _DocumentsExpiringScreenState();
}

class _DocumentsExpiringScreenState
    extends ConsumerState<DocumentsExpiringScreen> {
  ExpiringRange _range = ExpiringRange.days90;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.documents);
    }
  }

  void _open(ExpiringDocument document) => context.push(
    AppRoutes.documentDetail.replaceFirst(':documentId', document.id),
  );

  Future<void> _refresh() async {
    ref.invalidate(expiringDocumentsProvider);
    await ref.read(expiringDocumentsProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final documents = ref.watch(expiringDocumentsProvider);
    final list = documents.value;
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        bottom: false,
        child: documents.hasError && !documents.hasValue
            ? Column(
                children: [
                  Padding(
                    padding: context.aurora.symmetric(
                      horizontal: AuroraSpacing.screenPadH,
                      vertical: AuroraSpacing.screenPadTop,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: DocsBackLink(
                        label: DocsCopy.expiringBack,
                        onTap: _back,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ErrorView(
                      message: DocsCopy.expiringLoadError,
                      onRetry: () => ref.invalidate(expiringDocumentsProvider),
                    ),
                  ),
                ],
              )
            : list != null && list.isEmpty
            ? Column(
                children: [
                  Padding(
                    padding: context.aurora.symmetric(
                      horizontal: AuroraSpacing.screenPadH,
                      vertical: AuroraSpacing.screenPadTop,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: DocsBackLink(
                        label: DocsCopy.expiringBack,
                        onTap: _back,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: EmptyState(
                      icon: CupertinoIcons.calendar,
                      title: DocsCopy.expiringNoDatesTitle,
                      subtitle: DocsCopy.expiringNoDatesSubtitle,
                    ),
                  ),
                ],
              )
            : _page(
                count: list?.length,
                body: AuroraSkeletonSwitcher(
                  loading: list == null,
                  skeleton: const ExpiringSkeleton(),
                  child: list == null
                      ? const SizedBox.shrink()
                      : _content(list),
                ),
              ),
      ),
    );
  }

  /// The range tabs only decide how many urgency bands show, so every band
  /// stays in the tree and [AuroraResortList] moves the rest (C9).
  bool _shows(ExpiringBand band) => switch (_range) {
    ExpiringRange.all => true,
    ExpiringRange.days90 => band != ExpiringBand.later,
    ExpiringRange.days30 => band == ExpiringBand.next30,
  };

  Widget _content(List<ExpiringDocument> list) {
    final a = context.aurora;
    final every = ExpiringGroups.of(list, ExpiringRange.all);
    final groups = ExpiringGroups.of(list, _range);
    final gap = SizedBox(height: a.of(AuroraSpacing.space9));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraRevealItem(
          index: 0,
          child: ExpiringRangeTabs(
            selected: _range,
            onSelect: (r) => setState(() => _range = r),
          ),
        ),
        gap,
        ExpiringEmptyRange(
          visible: !groups.hasUpcoming,
          message: DocsCopy.nothingEndsWithin(
            _range.withinDays ?? DocsExpiry.soonDays,
          ),
          gap: a.of(AuroraSpacing.space9),
        ),
        AuroraRevealItem(
          index: 1,
          child: AuroraResortList<ExpiringGroup>(
            items: every.upcoming,
            keyOf: (g) => g.band,
            isVisible: (g) => _shows(g.band),
            builder: (context, group) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExpiringGroupSection(
                  group: group,
                  onOpen: _open,
                  onRenew: (document) => context.push(
                    DocumentRenewal.location(
                      AppRoutes.documentsUpload,
                      document.id,
                    ),
                  ),
                ),
                gap,
              ],
            ),
          ),
        ),
        if (groups.ended.isNotEmpty) ...[
          AuroraRevealItem(
            index: 2,
            child: ExpiringEndedSection(documents: groups.ended, onOpen: _open),
          ),
          gap,
        ],
        AuroraRevealItem(
          index: 3,
          child: Text(
            DocsCopy.expiringFooter,
            textAlign: TextAlign.center,
            style: AuroraType.helper,
          ),
        ),
      ],
    );
  }

  Widget _page({required int? count, required Widget body}) {
    final a = context.aurora;
    return DocsScrollPage(
      onRefresh: _refresh,
      topPadding: AuroraSpacing.screenPadTop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: DocsBackLink(label: DocsCopy.expiringBack, onTap: _back),
          ),
          SizedBox(height: a.of(AuroraSpacing.space3)),
          Text(
            count == null
                ? DocsCopy.expiringEyebrow
                : DocsCopy.expiringEyebrowCount(count),
            style: AuroraType.label,
          ),
          SizedBox(height: a.of(AuroraSpacing.space2)),
          Semantics(
            header: true,
            child: Text(
              DocsCopy.expiringTitle,
              style: AuroraDocsCType.screenTitle,
            ),
          ),
          SizedBox(height: a.of(AuroraSpacing.space7)),
          body,
        ],
      ),
    );
  }
}
