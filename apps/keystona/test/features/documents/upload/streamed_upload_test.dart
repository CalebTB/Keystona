import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:keystona/features/documents/services/document_upload_repository.dart';

void main() {
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('streamed_upload');
    file = File('${dir.path}/a.bin')..writeAsBytesSync(List.filled(1000, 7));
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('reports real bytes sent, then finishes at the full length', () async {
    late http.BaseRequest seen;
    var received = 0;
    final client = MockClient.streaming((request, body) async {
      seen = request;
      await for (final chunk in body) {
        received += chunk.length;
      }
      return http.StreamedResponse(const Stream.empty(), 200);
    });
    final steps = <int>[];
    await StreamedStorageUpload.post(
      client: client,
      url: Uri.parse('https://x.test/storage/v1/object/documents/u/p/f.pdf'),
      headers: {
        'Authorization': 'Bearer t',
        'apikey': 'k',
        'content-type': 'application/pdf',
        'x-upsert': 'false',
      },
      file: file,
      length: 1000,
      onBytes: (sent, total) {
        expect(total, 1000);
        steps.add(sent);
      },
    );
    expect(received, 1000);
    expect(steps.last, 1000);
    expect(steps, orderedEquals([...steps]..sort()));
    expect(seen.method, 'POST');
    expect(seen.headers['Authorization'], 'Bearer t');
    expect(seen.headers['x-upsert'], 'false');
    expect(seen.contentLength, 1000);
  });

  test('a refusal becomes a generic exception with the status only', () async {
    final client = MockClient.streaming((request, body) async {
      await body.drain<void>();
      return http.StreamedResponse(Stream.value([1, 2]), 403);
    });
    expect(
      StreamedStorageUpload.post(
        client: client,
        url: Uri.parse('https://x.test/o'),
        headers: const {},
        file: file,
        length: 1000,
        onBytes: (_, _) {},
      ),
      throwsA(
        isA<StorageUploadException>().having(
          (e) => e.statusCode,
          'status',
          403,
        ),
      ),
    );
  });

  test('a dropped connection is a StorageUploadException', () async {
    final client = MockClient.streaming((request, body) async {
      throw const SocketException('gone');
    });
    expect(
      StreamedStorageUpload.post(
        client: client,
        url: Uri.parse('https://x.test/o'),
        headers: const {},
        file: file,
        length: 1000,
        onBytes: (_, _) {},
      ),
      throwsA(isA<StorageUploadException>()),
    );
  });
}
