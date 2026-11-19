import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_c.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../../core/widgets/snackbar_service.dart';
import '../../../../services/providers/service_providers.dart';
import '../../models/account_summary.dart';
import '../../providers/account_repository_provider.dart';
import '../../services/export_formatters.dart';
import '../../settings_copy.dart';
import 'delete_confirm_field.dart';
import 'delete_window_note.dart';

/// The "Delete your account?" alert (kit SettingsDelete).
class DeleteAccountDialog extends ConsumerStatefulWidget {
  const DeleteAccountDialog({super.key, this.clock = DateTime.now});

  /// Today, for the "log back in before" date. Tests pass a fixed day.
  final DateTime Function() clock;

  @override
  ConsumerState<DeleteAccountDialog> createState() =>
      _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<DeleteAccountDialog> {
  final TextEditingController _word = TextEditingController();
  bool _matches = false;
  bool _busy = false;

  @override
  void dispose() {
    _word.dispose();
    super.dispose();
  }

  void _onWord(String typed) {
    final matches = SettingsCopy.isDeleteWord(typed);
    if (matches != _matches) setState(() => _matches = matches);
  }

  /// Opens the export, then leaves this dialog behind.
  void _saveCopyFirst() {
    final router = GoRouter.maybeOf(context);
    Navigator.of(context).pop();
    router?.push(AppRoutes.settingsExport);
  }

  Future<void> _delete() async {
    final repository = ref.read(accountRepositoryProvider);
    final router = GoRouter.maybeOf(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      await repository.requestDeletion();
      await repository.signOut(everywhere: true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      SnackbarService.showError(context, SettingsDataCopy.deleteFailed);
      return;
    }
    // Signing out already sends the router to the welcome screen; going there
    // too covers a session that ended without a redirect.
    if (navigator.mounted) navigator.pop();
    router?.go(AppRoutes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final summary = ref.watch(accountSummaryProvider).value;
    final subscriber = ref.watch(isPremiumProvider);
    final until = ExportFormatters.monthDay(
      widget.clock().add(AuroraSettingsCLimits.deletionWindow),
    );

    return PopScope(
      canPop: !_busy,
      child: Dialog(
        backgroundColor: AuroraColors.paper,
        surfaceTintColor: AuroraStructure.transparent,
        insetPadding: EdgeInsets.symmetric(
          horizontal: a.of(AuroraSpacing.screenPadH),
          vertical: a.of(AuroraSpacing.space7),
        ),
        shape: const RoundedRectangleBorder(borderRadius: AuroraRadius.modal),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              a.of(AuroraSpacing.space8),
              a.of(AuroraSpacing.space9),
              a.of(AuroraSpacing.space8),
              a.of(AuroraSpacing.space8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: a.of(AuroraSpacing.space6),
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: _WarningRing(),
                ),
                Text(
                  SettingsCopy.deleteTitle,
                  style: AuroraSettingsCType.dialogTitle,
                ),
                _Lead(summary: summary),
                DeleteWindowNote(untilDate: until),
                if (subscriber)
                  Text(
                    SettingsDataCopy.deleteSubscriber,
                    style: AuroraType.bodySm.copyWith(
                      color: AuroraColors.inkSecondary,
                    ),
                  ),
                _SaveCopyLink(onTap: _busy ? null : _saveCopyFirst),
                DeleteConfirmField(
                  controller: _word,
                  matches: _matches,
                  enabled: !_busy,
                  onChanged: _onWord,
                ),
                PrimaryButton(
                  label: SettingsCopy.deleteConfirm,
                  tone: AuroraButtonTone.coral,
                  expand: true,
                  loading: _busy,
                  onPressed: _matches && !_busy ? _delete : null,
                ),
                SecondaryButton(
                  label: SettingsCopy.deleteKeep,
                  expand: true,
                  onPressed: _busy ? null : () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WarningRing extends StatelessWidget {
  const _WarningRing();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      width: a.of(AuroraSharedSizes.confirmIconCircle),
      height: a.of(AuroraSharedSizes.confirmIconCircle),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AuroraColors.coral,
          width: AuroraBorders.emphasis,
        ),
      ),
      child: Icon(
        CupertinoIcons.exclamationmark_triangle,
        size: a.of(AuroraSharedSizes.confirmIconGlyph),
        color: AuroraColors.coral,
      ),
    );
  }
}

/// "This removes your home's whole record — 12 documents, ..." with the counts
/// in bold; a plain line while the counts are not loaded.
class _Lead extends StatelessWidget {
  const _Lead({required this.summary});

  final AccountSummary? summary;

  @override
  Widget build(BuildContext context) {
    final body = AuroraType.bodyLg.copyWith(color: AuroraColors.inkBody);
    final s = summary;
    if (s == null) {
      return Text(SettingsDataCopy.deleteLeadFallback, style: body);
    }
    final counts = [
      ExportFormatters.count(s.documentsCount, 'document'),
      ExportFormatters.count(s.taskCompletionsCount, 'completed task'),
      ExportFormatters.count(s.projectsCount, 'project'),
    ].join(', ');
    return Text.rich(
      TextSpan(
        style: body,
        children: [
          const TextSpan(text: SettingsDataCopy.deleteLead),
          TextSpan(
            text: counts,
            style: body.copyWith(
              fontWeight: FontWeight.w700,
              color: AuroraColors.inkBody,
            ),
          ),
          const TextSpan(text: SettingsDataCopy.deleteTail),
        ],
      ),
    );
  }
}

class _SaveCopyLink extends StatelessWidget {
  const _SaveCopyLink({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: AuroraPressable(
        onTap: onTap,
        semanticLabel: SettingsCopy.deleteSaveCopy,
        enforceTouchTarget: true,
        child: Text(
          SettingsCopy.deleteSaveCopy,
          style: AuroraType.buttonSm.copyWith(color: AuroraColors.cobalt),
        ),
      ),
    );
  }
}
