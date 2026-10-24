import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../documents/models/document_category.dart';
import '../../documents/providers/document_categories_provider.dart';
import '../../documents/providers/document_upload_services_provider.dart';
import '../../documents/repositories/document_categories_repository.dart';
import '../../documents/services/document_upload_repository.dart';
import '../../../services/providers/service_providers.dart';

part 'budget_receipt_uploader.g.dart';

/// Saves a receipt photo to the Documents vault (the same upload API the
/// Docs tab uses) and returns the new document's id, ready for
/// `attachReceipt` / `setTripReceipt`.
class BudgetReceiptUploader {
  const BudgetReceiptUploader({
    required this.uploads,
    required this.categories,
    required this.enforceFreeLimit,
  });

  final DocumentUploadRepository uploads;
  final DocumentCategoriesRepository categories;
  final bool enforceFreeLimit;

  /// Words in the category name that mark the receipts category.
  static const String _receiptWord = 'receipt';

  Future<String> upload(File file, {required String name}) async {
    final all = await categories.fetchAll();
    final category = _receiptsCategory(all);
    final saved = await uploads.upload(
      DocumentUploadRequest(
        file: file,
        mimeType: mimeFor(file.path),
        name: name,
        categoryId: category.id,
        pageCount: 1,
        tags: const [],
      ),
      enforceFreeLimit: enforceFreeLimit,
      onProgress: (_) {},
    );
    return saved.id;
  }

  static DocumentCategory _receiptsCategory(List<DocumentCategory> all) {
    for (final c in all) {
      if (c.name.toLowerCase().contains(_receiptWord)) return c;
    }
    if (all.isEmpty) throw StateError('No document categories');
    return all.first;
  }

  /// MIME type from the file name; camera photos are JPEG unless named
  /// otherwise.
  static String mimeFor(String path) {
    final p = path.toLowerCase();
    if (p.endsWith('.png')) return 'image/png';
    if (p.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }
}

/// The receipt uploader. Tests override it with a fake.
@riverpod
BudgetReceiptUploader budgetReceiptUploader(Ref ref) => BudgetReceiptUploader(
      uploads: ref.watch(documentUploadRepositoryProvider),
      categories: ref.watch(documentCategoriesRepositoryProvider),
      enforceFreeLimit: !ref.watch(isPremiumProvider),
    );
