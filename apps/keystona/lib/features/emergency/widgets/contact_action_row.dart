import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../contacts_copy.dart';

/// Call (wide, filled), Text (outline) and Pin (coral when pinned).
class ContactActionRow extends StatelessWidget {
  const ContactActionRow({
    super.key,
    required this.pinned,
    required this.onCall,
    required this.onText,
    required this.onPin,
  });

  final bool pinned;
  final VoidCallback onCall;
  final VoidCallback onText;
  final VoidCallback onPin;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(width: a.of(AuroraSpacing.space3));
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: AuroraContactSizes.callFlex,
            child: _ActionButton(
              label: ContactsCopy.call,
              icon: Icons.phone_outlined,
              onTap: onCall,
              fill: AuroraColors.cobalt,
              foreground: AuroraColors.paper,
              wide: true,
            ),
          ),
          gap,
          Expanded(
            flex: AuroraContactSizes.smallActionFlex,
            child: _ActionButton(
              label: ContactsCopy.text,
              icon: Icons.mail_outline,
              onTap: onText,
              border: AuroraColors.cobalt,
              foreground: AuroraColors.cobalt,
            ),
          ),
          gap,
          Expanded(
            flex: AuroraContactSizes.smallActionFlex,
            child: _ActionButton(
              label: pinned ? ContactsCopy.pinned : ContactsCopy.pin,
              icon: pinned ? Icons.push_pin : Icons.push_pin_outlined,
              onTap: onPin,
              fill: pinned ? AuroraColors.coral : null,
              border: pinned ? null : AuroraColors.inkBorderStrong,
              foreground: pinned ? AuroraColors.paper : AuroraColors.ink,
              selected: pinned,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.foreground,
    this.fill,
    this.border,
    this.wide = false,
    this.selected,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color foreground;
  final Color? fill;
  final Color? border;
  final bool wide;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final text = wide
        ? AuroraContactType.callLabel
        : AuroraContactType.actionLabel;
    final glyph = Icon(
      icon,
      size: a.of(AuroraContactSizes.actionGlyph),
      color: foreground,
    );
    final words = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: text.copyWith(color: foreground),
    );
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      selected: selected,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraContactSizes.actionHeight),
        ),
        padding: a.symmetric(horizontal: AuroraSpacing.space2),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: AuroraRadius.xl,
          border: border == null
              ? null
              : Border.all(color: border!, width: AuroraBorders.emphasis),
        ),
        child: Center(
          child: wide
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    glyph,
                    SizedBox(width: a.of(AuroraSpacing.space3)),
                    Flexible(child: words),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    glyph,
                    SizedBox(height: a.of(AuroraSpacing.space1 / 2)),
                    words,
                  ],
                ),
        ),
      ),
    );
  }
}
