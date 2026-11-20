import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:keystona/core/theme/aurora_docs_ocr.dart';
import 'package:keystona/features/documents/models/document_ocr.dart';
import 'package:keystona/features/documents/services/document_ocr_service.dart';
import 'package:keystona/features/documents/services/ocr_function_client.dart';
import 'package:keystona/features/documents/services/ocr_item_lookup.dart';
import 'package:keystona/features/documents/services/page_downscaler.dart';

class _Client implements OcrFunctionClient {
  _Client(this.reading, {this.error});
  final OcrReading reading;
  final Object? error;
  List<OcrPage>? sent;

  @override
  Future<OcrReading> readPages(List<OcrPage> pages) async {
    sent = pages;
    if (error != null) throw error!;
    return reading;
  }
}

class _Lookup implements OcrItemLookup {
  _Lookup(this.found, {this.fail = false});
  final List<OcrItem> found;
  final bool fail;

  @override
  Future<List<OcrItem>> items() async {
    if (fail) throw StateError('down');
    return found;
  }
}

class _Downscaler implements PageDownscaler {
  int calls = 0;
  @override
  Future<OcrPage> prepare(File file) async {
    calls++;
    return OcrPage(bytes: Uint8List(3), mediaType: 'image/jpeg');
  }
}

const _reading = OcrReading(
  textSummary: 'Northline · Limited Warranty Certificate',
  name: 'Northline furnace warranty',
  category: 'Warranties & Manuals',
  expirationDate: '2036-03-14',
  expirationPage: 3,
  brand: 'Northline',
  model: 'NF95-080B',
  serial: '2103A47719',
);

const _furnace = OcrItem(
  id: 's-1',
  isAppliance: false,
  name: 'Furnace',
  brand: 'Northline',
  model: 'NF95-080B',
  serial: '2103A47719',
);

RemoteDocumentOcrService _service({
  OcrReading reading = _reading,
  List<OcrItem> items = const [_furnace],
  Object? error,
  bool lookupFails = false,
  PageDownscaler? downscaler,
}) => RemoteDocumentOcrService(
  client: _Client(reading, error: error),
  lookup: _Lookup(items, fail: lookupFails),
  downscaler: downscaler ?? _Downscaler(),
);

final _page = File('page.jpg');

void main() {
  group('stages', () {
    test('emits one progress per stage and fills fields as it goes', () async {
      final all = await _service().read([_page]).toList();
      expect(all.map((p) => p.completed), [1, 2, 3, 4]);
      expect(all.last.isFinished, isTrue);

      final one = all[0].result;
      expect(one.textSummary, _reading.textSummary);
      expect(one.name, isNull);
      expect(one.expirationDate, isNull);
      expect(one.link, isNull);

      final two = all[1].result;
      expect(two.name, 'Northline furnace warranty');
      expect(two.categoryName, 'Warranties & Manuals');
      expect(two.expirationDate, isNull);
      expect(two.link, isNull);

      final three = all[2].result;
      expect(three.expirationDate, DateTime(2036, 3, 14));
      expect(three.expirationPage, 3);
      expect(three.link, isNull);

      final four = all[3].result;
      expect(four.link, isNotNull);
      expect(four.name, 'Northline furnace warranty');
      expect(four.expirationPage, 3);
    });

    test('null fields stay null', () async {
      final all = await _service(
        reading: const OcrReading(),
      ).read([_page]).toList();
      final r = all.last.result;
      expect(r.textSummary, isNull);
      expect(r.name, isNull);
      expect(r.expirationDate, isNull);
      expect(r.link, isNull);
    });

    test('a bad date is ignored, not fatal', () async {
      final all = await _service(
        reading: const OcrReading(expirationDate: 'soon'),
      ).read([_page]).toList();
      expect(all.last.result.expirationDate, isNull);
    });
  });

  group('link matching', () {
    OcrLink? match(OcrReading r, List<OcrItem> items) => matchOcrItem(r, items);

    test('describes the match', () {
      final link = match(_reading, const [_furnace])!;
      expect(link.id, 's-1');
      expect(link.isAppliance, isFalse);
      expect(link.name, 'Furnace');
      expect(link.summary, 'Your furnace — serial 2103A47719');
      expect(link.matchedOn, 'serial 2103A47719');
    });

    test('serial beats model beats brand', () {
      const bySerial = OcrItem(
        id: 'a',
        isAppliance: true,
        name: 'Heater',
        serial: '2103a47719',
      );
      const byModel = OcrItem(
        id: 'b',
        isAppliance: false,
        name: 'Furnace',
        model: 'NF95-080B',
      );
      const byBrand = OcrItem(
        id: 'c',
        isAppliance: false,
        name: 'Boiler',
        brand: 'Northline',
      );
      expect(match(_reading, [byBrand, byModel, bySerial])!.id, 'a');
      expect(match(_reading, [byBrand, byModel])!.id, 'b');
      expect(match(_reading, [byBrand])!.id, 'c');
      expect(match(_reading, [byBrand])!.matchedOn, 'brand Northline');
    });

    test('ignores case, spaces and dashes', () {
      const item = OcrItem(
        id: 'm',
        isAppliance: false,
        name: 'Furnace',
        model: 'nf95 080b',
      );
      expect(match(_reading, [item])!.id, 'm');
    });

    test('no match gives null', () {
      const other = OcrItem(
        id: 'x',
        isAppliance: false,
        name: 'Pump',
        brand: 'Acme',
        model: 'Z',
        serial: '1',
      );
      expect(match(_reading, [other]), isNull);
      expect(match(_reading, const []), isNull);
    });

    test('empty values never match', () {
      const blank = OcrItem(
        id: 'x',
        isAppliance: false,
        name: 'Pump',
        serial: '',
      );
      expect(match(const OcrReading(serial: ''), [blank]), isNull);
      expect(match(const OcrReading(), [blank]), isNull);
    });

    test(
      'a failed lookup leaves the link empty and the reading intact',
      () async {
        final all = await _service(lookupFails: true).read([_page]).toList();
        expect(all.last.isFinished, isTrue);
        expect(all.last.result.link, isNull);
        expect(all.last.result.name, 'Northline furnace warranty');
      },
    );
  });

  group('errors', () {
    test('a failed request is a stream error', () async {
      final stream = _service(error: StateError('502')).read([_page]);
      await expectLater(stream, emitsError(isA<StateError>()));
    });

    test('a failed request emits no progress', () async {
      final got = <OcrProgress>[];
      await _service(error: StateError('x'))
          .read([_page])
          .listen(got.add, onError: (_) {})
          .asFuture<void>()
          .catchError((_) {});
      expect(got, isEmpty);
    });
  });

  group('downscaling', () {
    test('every page goes through the downscaler before sending', () async {
      final scaler = _Downscaler();
      final client = _Client(_reading);
      await RemoteDocumentOcrService(
        client: client,
        lookup: _Lookup(const []),
        downscaler: scaler,
      ).read([_page, _page]).toList();
      expect(scaler.calls, 2);
      expect(client.sent, hasLength(2));
      expect(client.sent!.first.bytes, hasLength(3));
    });

    test('a large image shrinks to the longest side and fewer bytes', () {
      final big = img.Image(width: 3200, height: 2400);
      var seed = 7;
      for (final p in big) {
        seed = (seed * 1103515245 + 12345) & 0x7fffffff;
        p.setRgb(seed & 255, (seed >> 8) & 255, (seed >> 16) & 255);
      }
      final source = Uint8List.fromList(img.encodePng(big));
      final out = downscalePage(source);
      final decoded = img.decodeJpg(out)!;
      expect(decoded.width, AuroraOcrRules.maxPageSide);
      expect(decoded.height, 1200);
      expect(out.length, lessThan(source.length));
    });

    test('a tall image is limited on its height', () {
      final tall = img.Image(width: 1000, height: 4000);
      final out = downscalePage(Uint8List.fromList(img.encodePng(tall)));
      final decoded = img.decodeJpg(out)!;
      expect(decoded.height, AuroraOcrRules.maxPageSide);
      expect(decoded.width, 400);
    });

    test('a small image is not enlarged', () {
      final small = img.Image(width: 300, height: 200);
      final decoded = img.decodeJpg(
        downscalePage(Uint8List.fromList(img.encodePng(small))),
      )!;
      expect(decoded.width, 300);
    });

    test('an unreadable image throws', () {
      expect(
        () => downscalePage(Uint8List.fromList([1, 2, 3])),
        throwsFormatException,
      );
    });

    test('a PDF is sent as it is', () async {
      final dir = Directory.systemTemp.createTempSync();
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/a.pdf')
        ..writeAsBytesSync([37, 80, 68, 70]);
      final page = await const IsolatePageDownscaler().prepare(file);
      expect(page.mediaType, 'application/pdf');
      expect(page.bytes, [37, 80, 68, 70]);
    });
  });

  test('OcrReading reads the function reply', () {
    final r = OcrReading.fromJson({
      'text_summary': 'x',
      'category': 'Insurance',
      'expiration_date': '2030-01-02',
      'expiration_page': 2.0,
      'serial': null,
    });
    expect(r.category, 'Insurance');
    expect(r.expirationPage, 2);
    expect(r.serial, isNull);
  });
}
