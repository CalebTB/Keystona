import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_home_tab_a.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_arch_refresh.dart';
import '../../report/providers/report_services_provider.dart';
import '../models/home_snapshot.dart';
import '../providers/home_provider.dart';
import '../providers/home_session_provider.dart';
import '../services/home_format.dart';
import '../services/home_greeting.dart';
import '../services/home_state_service.dart';
import '../services/home_subtitle_service.dart';
import '../widgets/home_body.dart';
import '../widgets/offline/home_offline_banner.dart';
import '../widgets/offline/home_sync_chip.dart';
import '../widgets/shared/home_error_view.dart';
import '../widgets/shared/home_header.dart';
import '../widgets/shared/home_skeleton.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';

/// Home tab root (kit: Sprint 6). Header, offline banner, pull-to-refresh,
/// skeleton and error states; the body for the snapshot's state is
/// [HomeBody].
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// `last_app_open` is written once per screen, after the first snapshot
  /// (so "While you were away" was read before it is overwritten). Never from
  /// `build()`.
  bool _openRecorded = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(homeProvider, (_, next) {
      if (next.hasValue) _recordOpen();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(homeProvider).hasValue) _recordOpen();
    });
  }

  void _recordOpen() {
    if (_openRecorded) return;
    _openRecorded = true;
    ref.read(homeProvider.notifier).markAppOpened();
    _refreshReport(ref.read(homeProvider).value?.propertyId);
  }

  /// "Stays up to date" report: at most one check per app open (the refresher
  /// also throttles to 6 h and skips when no report was ever published, so
  /// free users make no call). Never blocks or throws into the UI.
  void _refreshReport(String? propertyId) {
    if (propertyId == null) return;
    final refresher = ref.read(reportRefresherProvider);
    unawaited(
      refresher.maybeRefresh(propertyId).then<void>((_) {}, onError: (_) {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(homeProvider);
    final snapshot = async.value;
    final notifier = ref.read(homeProvider.notifier);
    return CupertinoPageScaffold(
      backgroundColor: AuroraColors.paper,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (snapshot != null && !snapshot.online)
              HomeOfflineBanner(lastSynced: snapshot.lastSynced),
            Expanded(
              // C10: only the first load reveals; a refresh, a state change
              // or coming back to the tab keeps the content at rest.
              child: AuroraSkeletonSwitcher(
                loading: snapshot == null && !async.hasError,
                skeleton: const _HomeLoading(),
                child: snapshot != null
                    ? _HomeContent(
                        snapshot: snapshot,
                        onRefresh: notifier.refresh,
                      )
                    : HomeErrorView(
                        onRetry: notifier.refresh,
                        onEmergency: () => context.push(AppRoutes.emergency),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeLoading extends StatelessWidget {
  const _HomeLoading();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        a.of(AuroraSpacing.screenPadH),
        a.of(AuroraHomeTabSizes.pageTop),
        a.of(AuroraSpacing.screenPadH),
        a.of(AuroraHomeTabSizes.pageBottom),
      ),
      child: const HomeSkeleton(),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent({required this.snapshot, required this.onRefresh});

  final HomeSnapshot snapshot;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final hidden = ref.watch(
      homeSessionProvider.select((s) => s.hiddenBannerIds),
    );
    final state = HomeStateService.select(snapshot);
    final subtitle = HomeSubtitleService.build(
      snapshot,
      state,
      hiddenBannerIds: hidden,
    );
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        AuroraArchRefresh(onRefresh: onRefresh),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  a.of(AuroraSpacing.screenPadH),
                  a.of(AuroraHomeTabSizes.pageTop),
                  a.of(AuroraSpacing.screenPadH),
                  a.of(AuroraHomeTabSizes.pageBottom),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuroraRevealItem(
                      index: 0,
                      child: HomeHeader(
                        eyebrow: HomeFormat.eyebrowDate(snapshot.now),
                        greeting: HomeGreeting.line(
                          state: state,
                          now: snapshot.now,
                          name: snapshot.firstName,
                        ),
                        subtitle: subtitle.text,
                        subtitleUrgent: subtitle.urgent,
                        onBell: () => context.push(AppRoutes.notifications),
                        trailing: const HomeSyncChip(),
                      ),
                    ),
                    SizedBox(height: a.of(AuroraHomeTabSizes.sectionGap)),
                    AuroraRevealItem(
                      index: 1,
                      child: HomeBody(snapshot: snapshot),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
