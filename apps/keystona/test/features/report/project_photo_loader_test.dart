import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/report/services/project_photo_loader.dart';

const _project = 'proj-1';
const _mine = 'user/prop/$_project/a.jpg';

void main() {
  test('only paths of this project count', () {
    expect(ProjectPhotoLoader.belongsTo(_mine, _project), isTrue);
    expect(
      ProjectPhotoLoader.belongsTo('user/prop/other/a.jpg', _project),
      isFalse,
    );
    expect(
      ProjectPhotoLoader.belongsTo('user/prop/$_project', _project),
      isFalse,
    );
    expect(
      ProjectPhotoLoader.belongsTo('user/../$_project/x/a.jpg', _project),
      isFalse,
    );
  });

  test(
    'signs and downloads only the owner paths; failures are skipped',
    () async {
      final signed = <String>[];
      final fetched = <Uri>[];
      final loader = ProjectPhotoLoader(
        sign: (paths) async {
          signed.addAll(paths);
          return {for (final p in paths) p: 'https://files.example/$p'};
        },
        fetch: (url) async {
          fetched.add(url);
          if (url.path.endsWith('bad.jpg')) throw StateError('boom');
          return Uint8List.fromList([1]);
        },
        shrink: (bytes, width) async => bytes,
      );
      final out = await loader.load(_project, [
        _mine,
        'user/prop/$_project/bad.jpg',
        'user/prop/someone-else/x.jpg',
        null,
      ]);
      expect(signed, [_mine, 'user/prop/$_project/bad.jpg']);
      expect(out.keys, [_mine]);
      expect(fetched, hasLength(2));
    },
  );
}
