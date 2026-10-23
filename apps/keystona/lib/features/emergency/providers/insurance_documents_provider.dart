import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../services/supabase_service.dart';
import '../repositories/insurance_documents_repository.dart';

part 'insurance_documents_provider.g.dart';

/// Tests override this with a fake.
@riverpod
InsuranceDocumentsRepository insuranceDocumentsRepository(Ref ref) =>
    SupabaseInsuranceDocumentsRepository(SupabaseService.client);

/// PDFs offered by the document link picker.
@riverpod
Future<List<LinkableDocument>> linkablePdfs(Ref ref) =>
    ref.watch(insuranceDocumentsRepositoryProvider).fetchPdfs();
