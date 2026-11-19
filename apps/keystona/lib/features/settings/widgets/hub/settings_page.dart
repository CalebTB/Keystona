import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';

/// The scrolling frame of a Settings screen: safe area, optional pull to
/// refresh, content centered and width-capped on wide screens. Short content
/// still scrolls so large text and small phones never overflow.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.child, this.onRefresh});

  final Widget child;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final scroll = CustomScrollView(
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
                  a.of(AuroraSpacing.screenPadBottom),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ],
    );
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: onRefresh == null
            ? scroll
            : RefreshIndicator.adaptive(onRefresh: onRefresh!, child: scroll),
      ),
    );
  }
}
