import 'package:flutter/material.dart';

import '../../../../core/widgets/aurora/aurora_arch_refresh.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../../core/widgets/offline_copy.dart';

/// The frame of every budget screen: paper scaffold, safe area, pull to
/// refresh, a scroll view capped at the content width, a top bar and a body.
class BudgetPage extends StatelessWidget {
  const BudgetPage({
    super.key,
    required this.topBar,
    required this.body,
    required this.onRefresh,
    this.padBody = true,
  });

  final Widget topBar;
  final Widget body;
  final Future<void> Function() onRefresh;

  /// False for a body that pads itself (full-width error and empty states).
  final bool padBody;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final side = a.of(AuroraSpacing.screenPadH);
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            AuroraArchRefresh(onRefresh: onRefresh),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: a.of(AuroraSpacing.screenPadTop),
                      bottom: a.of(AuroraSpacing.screenPadBottom),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const OfflineBanner(detail: OfflineCopy.emergencyWorks),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: side),
                          child: topBar,
                        ),
                        SizedBox(height: a.of(AuroraSpacing.space3)),
                        Padding(
                          padding: padBody
                              ? EdgeInsets.symmetric(horizontal: side)
                              : EdgeInsets.zero,
                          child: body,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
