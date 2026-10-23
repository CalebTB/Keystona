import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/aurora_colors.dart';
import '../models/shutoff_detail.dart';
import '../providers/shutoff_detail_provider.dart';
import '../widgets/shutoff_setup/shutoff_local_sheet.dart';
import '../widgets/shutoff_setup/shutoff_setup_sheet.dart';

/// Which sheet a [ShutoffSheetHostScreen] opens.
enum ShutoffSheetKind { setup, localAdd }

/// A route target for a deep link to a shutoff sheet:
/// `/emergency/shutoffs/:type/edit` (Setup) and
/// `/emergency/shutoffs/:type/local/add` (Local). The sheets are normally
/// opened from the shutoff pages; this page opens the sheet once, on entry,
/// and pops itself when the sheet closes.
class ShutoffSheetHostScreen extends ConsumerStatefulWidget {
  const ShutoffSheetHostScreen.setup({super.key, required this.utilityType})
      : kind = ShutoffSheetKind.setup;

  const ShutoffSheetHostScreen.localAdd({super.key, required this.utilityType})
      : kind = ShutoffSheetKind.localAdd;

  final String utilityType;
  final ShutoffSheetKind kind;

  @override
  ConsumerState<ShutoffSheetHostScreen> createState() =>
      _ShutoffSheetHostScreenState();
}

class _ShutoffSheetHostScreenState
    extends ConsumerState<ShutoffSheetHostScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    if (!mounted) return;
    switch (widget.kind) {
      case ShutoffSheetKind.setup:
        await ShutoffSetupSheet.open(context, ref, widget.utilityType);
      case ShutoffSheetKind.localAdd:
        ShutoffDetail? detail;
        try {
          detail = await ref.read(
            shutoffDetailProvider(widget.utilityType).future,
          );
        } catch (_) {
          // Without the shutoff there is nothing to add a local to.
        }
        if (!mounted) return;
        if (detail != null) {
          await ShutoffLocalSheet.open(context, ref, detail);
        }
    }
    if (mounted && context.canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context) =>
      const Scaffold(backgroundColor: AuroraColors.paper);
}
