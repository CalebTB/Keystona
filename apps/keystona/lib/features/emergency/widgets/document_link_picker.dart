import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../core/widgets/error_view.dart';
import '../insurance_copy.dart';
import '../providers/insurance_documents_provider.dart';
import '../../../core/widgets/aurora/aurora_loader.dart';

/// Opens the PDF picker and returns the chosen document, or null on cancel.
Future<({String id, String name})?> showDocumentLinkPicker(
  BuildContext context,
) {
  return AuroraSheet.show<({String id, String name})>(
    context,
    title: InsuranceCopy.pdfPickerTitle,
    child: const _PdfList(),
  );
}

class _PdfList extends ConsumerWidget {
  const _PdfList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final docs = ref.watch(linkablePdfsProvider);
    return docs.when(
      loading: () => const Center(child: AuroraLoader()),
      error: (_, _) => ErrorView(
        message: InsuranceCopy.pdfPickerError,
        onRetry: () => ref.invalidate(linkablePdfsProvider),
      ),
      data: (list) {
        if (list.isEmpty) {
          return Padding(
            padding: a.all(AuroraSpacing.space9),
            child: Text(
              InsuranceCopy.pdfPickerEmpty,
              textAlign: TextAlign.center,
              style: AuroraType.body.copyWith(color: AuroraColors.inkBody),
            ),
          );
        }
        return Column(
          children: [
            for (final doc in list)
              AuroraPressable(
                onTap: () => Navigator.of(context).pop(doc),
                semanticLabel: doc.name,
                child: Container(
                  constraints: BoxConstraints(
                    minHeight: a.minControl(AuroraSizes.actionRow),
                  ),
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      Icon(
                        Icons.picture_as_pdf_outlined,
                        size: a.of(AuroraIconSizes.xl),
                        color: AuroraColors.ink,
                      ),
                      SizedBox(width: a.of(AuroraSpacing.space5)),
                      Expanded(
                        child: Text(
                          doc.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AuroraType.rowTitle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
