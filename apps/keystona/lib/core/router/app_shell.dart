import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../motion/haptics.dart';
import '../motion/sheets/sheet_depth.dart';
import '../theme/aurora_colors.dart';
import '../theme/aurora_radius.dart';
import '../theme/aurora_scale.dart';
import '../theme/aurora_sizes.dart';
import '../theme/aurora_spacing.dart';
import '../theme/aurora_tab_icons.dart';
import '../theme/aurora_typography.dart';
import 'app_router.dart';
import 'shell/docs_fly_controller.dart';
import 'shell/docs_fly_host.dart';
import 'shell/docs_tab_icon.dart';
import 'shell/shell_banner_layer.dart';

/// Persistent bottom-navigation shell that wraps the five primary tabs.
///
/// Each tab maintains its own navigation stack via [AuroraTabStack].
/// Tab state is preserved when switching — the user returns to where they left
/// off in each branch.
///
/// It also hosts, once for the whole app, the floating banners above the tab
/// bar ([ShellBannerLayer]: D5 offline uploads, D9 offline queue) and C4's
/// flight into the Docs tab ([DocsFlyHost], bump and badge on the Docs icon).
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey _docsIconKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final shell = widget.navigationShell;
    final emergency = GoRouterState.of(
      context,
    ).uri.path.startsWith(AppRoutes.emergency);
    return DocsFlyHost(
      currentIndex: shell.currentIndex,
      iconKey: _docsIconKey,
      child: SheetDepthScaler(
        child: Scaffold(
          backgroundColor: AuroraColors.paper,
          body: Stack(
            fit: StackFit.expand,
            children: [
              shell,
              ShellBannerLayer(
                tabIndex: shell.currentIndex,
                emergency: emergency,
              ),
            ],
          ),
          bottomNavigationBar: Consumer(
            builder: (context, ref, _) {
              final fly = ref.read(shellDocsFlyProvider);
              return ListenableBuilder(
                listenable: fly,
                builder: (context, _) => AppTabBar(
                  currentIndex: shell.currentIndex,
                  docsBadge: fly.badge,
                  docsBumpToken: fly.bumpToken,
                  docsIconKey: _docsIconKey,
                  onTap: (index) {
                    if (index == DocsFlyHost.docsTab) fly.clearBadge();
                    shell.goBranch(
                      index,
                      initialLocation: index == shell.currentIndex,
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Aurora tab bar (kit nav "Main tabs"): paper surface, hairline top border,
/// five equal columns. Inactive tabs are ink 35%; the active tab is coral with
/// a coral bar on top. Height is [AuroraSizes.tabBarHeight] at minimum and
/// grows with the text scale and the bottom safe-area inset.
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.docsBadge = 0,
    this.docsBumpToken = 0,
    this.docsIconKey,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  /// C4: new scanned documents, shown as a count on the Docs icon.
  final int docsBadge;
  final int docsBumpToken;

  /// Key of the Docs icon, so the page flying in knows where to land.
  final Key? docsIconKey;

  static const int _docsIndex = 1;

  static const _tabs = [
    _TabItem(label: 'Home', icon: AuroraTabIcon.home),
    _TabItem(label: 'Docs', icon: AuroraTabIcon.docs),
    _TabItem(label: 'Tasks', icon: AuroraTabIcon.tasks),
    _TabItem(label: 'Projects', icon: AuroraTabIcon.projects),
    _TabItem(label: 'Settings', icon: AuroraTabIcon.settings),
  ];

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    final bottomPad = math.max(inset, a.of(AuroraSharedSizes.tabPadBottomMin));
    return Container(
      constraints: BoxConstraints(minHeight: a.of(AuroraSizes.tabBarHeight)),
      decoration: const BoxDecoration(
        color: AuroraColors.paper,
        border: Border(
          top: BorderSide(
            color: AuroraColors.inkBorder,
            width: AuroraBorders.hairline,
          ),
        ),
      ),
      padding: EdgeInsets.only(bottom: bottomPad),
      child: Semantics(
        container: true,
        label: 'Main tabs',
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _tabs.length; i++)
                Expanded(
                  child: _TabCell(
                    item: _tabs[i],
                    active: i == currentIndex,
                    decorateIcon: i == _docsIndex
                        ? (icon) => DocsTabIcon(
                            key: docsIconKey,
                            badge: docsBadge,
                            bumpToken: docsBumpToken,
                            child: icon,
                          )
                        : null,
                    onTap: () {
                      if (i != currentIndex) AuroraHaptics.selection(context);
                      onTap(i);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabCell extends StatelessWidget {
  const _TabCell({
    required this.item,
    required this.active,
    required this.onTap,
    this.decorateIcon,
  });

  final _TabItem item;
  final bool active;
  final VoidCallback onTap;

  /// Wraps the icon (the Docs tab's bump and badge).
  final Widget Function(Widget icon)? decorateIcon;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final color = active ? AuroraColors.coral : AuroraColors.inkPlaceholder;
    final icon = CustomPaint(
      size: Size.square(a.of(AuroraIconSizes.lg)),
      painter: AuroraTabIconPainter(icon: item.icon, color: color),
    );
    return Semantics(
      button: true,
      selected: active,
      label: item.label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AuroraSizes.minTouch),
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              if (active)
                Container(
                  width: a.of(AuroraSharedSizes.tabIndicatorWidth),
                  height: a.of(AuroraSharedSizes.tabIndicatorHeight),
                  decoration: const BoxDecoration(
                    color: AuroraColors.coral,
                    borderRadius: AuroraSharedRadius.barBottom,
                  ),
                ),
              Padding(
                padding: EdgeInsets.only(
                  top: a.of(AuroraSharedSizes.tabPadTop),
                  left: a.of(AuroraSpacing.space1),
                  right: a.of(AuroraSpacing.space1),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (decorateIcon case final decorate?)
                      decorate(icon)
                    else
                      icon,
                    SizedBox(height: a.of(AuroraSharedSizes.tabIconLabelGap)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        item.label,
                        maxLines: 1,
                        softWrap: false,
                        style: AuroraType.tabLabel.copyWith(
                          color: color,
                          fontWeight: active
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabItem {
  const _TabItem({required this.label, required this.icon});
  final String label;
  final AuroraTabIcon icon;
}
