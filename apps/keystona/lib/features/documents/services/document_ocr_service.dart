import 'dart:io';

import '../models/document_ocr.dart';
import 'ocr_function_client.dart';
import 'ocr_item_lookup.dart';
import 'page_downscaler.dart';

/// Reads scanned pages and reports what it finds, stage by stage.
abstract interface class DocumentOcrService {
  /// Emits an [OcrProgress] each time a stage finishes and ends after the
  /// last stage. Errors on the stream mean the document could not be read.
  Stream<OcrProgress> read(List<File> pages);
}

/// The real reader: the `process-document-ocr` Edge Function.
///
/// One request reads every page; the stages then report what came back, and
/// the last one matches the serial, model or brand against the user's own
/// systems and appliances.
class RemoteDocumentOcrService implements DocumentOcrService {
  const RemoteDocumentOcrService({
    required this.client,
    required this.lookup,
    this.downscaler = const IsolatePageDownscaler(),
  });

  final OcrFunctionClient client;
  final OcrItemLookup lookup;
  final PageDownscaler downscaler;

  @override
  Stream<OcrProgress> read(List<File> pages) async* {
    final prepared = await Future.wait(pages.map(downscaler.prepare));
    final reading = await client.readPages(prepared);

    var result = OcrResult(textSummary: reading.textSummary);
    yield OcrProgress(completed: 1, result: result);

    result = OcrResult(
      textSummary: result.textSummary,
      name: reading.name,
      categoryName: reading.category,
    );
    yield OcrProgress(completed: 2, result: result);

    result = OcrResult(
      textSummary: result.textSummary,
      name: result.name,
      categoryName: result.categoryName,
      expirationDate: _date(reading.expirationDate),
      expirationPage: reading.expirationPage,
    );
    yield OcrProgress(completed: 3, result: result);

    final link = await _match(reading);
    yield OcrProgress(
      completed: 4,
      result: OcrResult(
        textSummary: result.textSummary,
        name: result.name,
        categoryName: result.categoryName,
        expirationDate: result.expirationDate,
        expirationPage: result.expirationPage,
        link: link,
      ),
    );
  }

  static DateTime? _date(String? value) =>
      value == null ? null : DateTime.tryParse(value);

  /// Serial first, then model, then brand. A failed lookup means no link,
  /// not a failed reading.
  Future<OcrLink?> _match(OcrReading reading) async {
    final List<OcrItem> items;
    try {
      items = await lookup.items();
    } catch (_) {
      return null;
    }
    return matchOcrItem(reading, items);
  }
}

/// The first item that matches on serial, else on model, else on brand.
OcrLink? matchOcrItem(OcrReading reading, List<OcrItem> items) {
  final rules = <(String, String? Function(OcrItem), String?)>[
    ('serial', (i) => i.serial, reading.serial),
    ('model', (i) => i.model, reading.model),
    ('brand', (i) => i.brand, reading.brand),
  ];
  for (final (label, valueOf, wanted) in rules) {
    final key = _key(wanted);
    if (key == null) continue;
    for (final item in items) {
      final value = valueOf(item);
      if (_key(value) != key) continue;
      return OcrLink(
        id: item.id,
        isAppliance: item.isAppliance,
        name: item.name,
        summary:
            'Your ${item.name.toLowerCase()} \u2014 $label ${value!.trim()}',
        matchedOn: '$label ${value.trim()}',
      );
    }
  }
  return null;
}

/// Case, spacing and dash differences must not hide a match.
String? _key(String? value) {
  final key = value?.toLowerCase().replaceAll(RegExp(r'[\s\-]'), '');
  return (key == null || key.isEmpty) ? null : key;
}
