import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';

/// The scrolling page every contractor, document and note screen sits in:
/// safe area, pull-to-refresh, a centered column capped on wide screens, the
/// side gutter, and one gap between blocks.
class ProjdocPage extends StatelessWidget {
  const ProjdocPage({
    super.key,
    required this.children,
    required this.onRefresh,
    this.floating,
  });

  /// The blocks, top to bottom.
  final List<Widget> children;

  final Future<void> Function() onRefresh;

  /// Pinned over the bottom of the page (the Link sheet's call to action).
  final Widget? floating;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraPeopleSizes.sectionGap));
    final body = RefreshIndicator(
      color: AuroraColors.coral,
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    a.of(AuroraSpacing.screenPadH),
                    a.of(AuroraSpacing.screenPadTop),
                    a.of(AuroraSpacing.screenPadH),
                    a.of(AuroraPeopleSizes.bottomPad),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < children.length; i++) ...[
                        if (i > 0) gap,
                        children[i],
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: floating == null
            ? body
            : Column(
                children: [
                  Expanded(child: body),
                  floating!,
                ],
              ),
      ),
    );
  }
}
