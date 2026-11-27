/// The Phases page frame and its loading skeleton (split from
/// `phases_screen.dart`).
library;

import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/widgets/aurora/aurora_arch_refresh.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../widgets/phases/phases_header.dart';

/// Scrolling page frame: top bar, header, then [child], centered and capped on
/// wide screens.
class PhasesFrame extends StatelessWidget {
  const PhasesFrame({
    super.key,
    required this.topBar,
    required this.projectName,
    required this.child,
    this.hint,
    this.onRefresh,
  });

  final Widget topBar;
  final String? projectName;
  final Widget child;

  /// Line under the title (reorder mode: "Hold and drag to change the order").
  final String? hint;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final refresh = onRefresh;
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (refresh != null) AuroraArchRefresh(onRefresh: refresh),
        SliverToBoxAdapter(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  topBar,
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      a.of(AuroraSpacing.screenPadH),
                      0,
                      a.of(AuroraSpacing.screenPadH),
                      a.of(AuroraSpacing.screenPadBottom),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PhasesHeader(projectName: projectName, hint: hint),
                        SizedBox(height: a.of(AuroraSpacing.space8)),
                        child,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The loading frame. It scrolls when the space is bounded; it is also the
/// layer that fades out over the loaded page (unbounded height), where a
/// scroll view cannot sit, so there it is the plain column.
class PhasesFrameSkeleton extends StatelessWidget {
  const PhasesFrameSkeleton({
    super.key,
    required this.topBar,
    required this.projectName,
    required this.child,
  });

  final Widget topBar;
  final String? projectName;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final column = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            topBar,
            Padding(
              padding: EdgeInsets.fromLTRB(
                a.of(AuroraSpacing.screenPadH),
                0,
                a.of(AuroraSpacing.screenPadH),
                a.of(AuroraSpacing.screenPadBottom),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PhasesHeader(projectName: projectName),
                  SizedBox(height: a.of(AuroraSpacing.space8)),
                  child,
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.hasBoundedHeight
          ? SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: column,
            )
          : column,
    );
  }
}
