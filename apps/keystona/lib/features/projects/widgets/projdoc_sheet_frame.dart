import 'package:flutter/material.dart';

import '../../../core/widgets/aurora/aurora_arch_refresh.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_button.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';

/// The chrome of a form sheet: grabber, `Cancel | title | Save` header, a
/// hairline, then a scrolling padded body. Save is disabled while
/// [onSave] is null.
class ProjdocSheetFrame extends StatelessWidget {
  const ProjdocSheetFrame({
    super.key,
    required this.title,
    required this.cancelLabel,
    required this.onCancel,
    required this.child,
    this.saveLabel,
    this.onSave,
    this.status = SaveStatus.idle,
    this.onRefresh,
  });

  final String title;
  final String cancelLabel;
  final VoidCallback onCancel;

  /// Null hides the Save pill (a pick-only sheet).
  final String? saveLabel;
  final VoidCallback? onSave;
  final SaveStatus status;
  final Widget child;

  /// Pull-to-refresh on the body (the Link documents screen).
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: insets),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: a.of(AuroraSpacing.space3)),
            child: Container(
              width: a.of(AuroraSizes.grabberWidth),
              height: a.of(AuroraSizes.grabberHeight),
              decoration: const BoxDecoration(
                color: AuroraColors.inkBorderStrong,
                borderRadius: AuroraRadius.full,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              a.of(AuroraSpacing.screenPadH),
              a.of(AuroraSpacing.space2),
              a.of(AuroraSpacing.screenPadH),
              a.of(AuroraSpacing.space4),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AuroraPressable(
                      onTap: onCancel,
                      semanticLabel: cancelLabel,
                      enforceTouchTarget: true,
                      child: Text(cancelLabel, style: AuroraType.cancel),
                    ),
                  ),
                ),
                Flexible(
                  flex: 2,
                  child: Text(
                    title,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: AuroraType.sheetTitle,
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: saveLabel == null
                        ? const SizedBox.shrink()
                        : SaveButton(
                            label: saveLabel!,
                            onPressed: onSave,
                            status: status,
                            compact: true,
                          ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(
            height: AuroraBorders.hairline,
            thickness: AuroraBorders.hairline,
            color: AuroraColors.inkBorder,
          ),
          Expanded(child: _scrolling(context)),
        ],
      ),
    );
  }

  Widget _scrolling(BuildContext context) {
    final a = context.aurora;
    final refresh = onRefresh;
    return CustomScrollView(
      physics: refresh == null ? null : const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (refresh != null) AuroraArchRefresh(onRefresh: refresh),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              a.of(AuroraSpacing.screenPadH),
              a.of(AuroraSpacing.space8),
              a.of(AuroraSpacing.screenPadH),
              a.of(AuroraSpacing.space10) +
                  MediaQuery.paddingOf(context).bottom,
            ),
            child: child,
          ),
        ),
      ],
    );
  }
}
