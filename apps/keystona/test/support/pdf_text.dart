import 'dart:convert';
import 'dart:typed_data';

/// The text an uncompressed PDF from the `pdf` package shows, one entry per
/// text operator, joined by spaces (the writer emits each word on its own,
/// so a phrase never sits in the bytes whole).
///
/// Embedded TrueType fonts write glyph codes (`[<0003000A>]TJ`), not
/// characters, so each code is mapped back through the ToUnicode CMap of the
/// font selected by the preceding `Tf`. Built-in fonts' `[(word)]TJ` runs are
/// read as-is. Embedded font programs are skipped (they are large binary
/// streams that hold no shown text).
String pdfShownText(Uint8List bytes) {
  final raw = latin1.decode(bytes);
  final objects = _objects(raw);

  final fontCmaps = <String, Map<int, int>>{};
  final names = <String, String>{};
  final content = <String>[];
  objects.forEach((id, body) {
    if (body.contains('/Length1')) return; // a font program
    final ref = RegExp(r'/ToUnicode (\d+) 0 R').firstMatch(body);
    final cmap = ref == null ? null : objects[ref.group(1)!];
    if (cmap != null && cmap.contains('beginbfchar')) {
      fontCmaps[id] = _cmap(cmap);
    }
    for (final m in RegExp(r'/(F\d+) (\d+) 0 R').allMatches(body)) {
      names[m.group(1)!] = m.group(2)!;
    }
    if (body.contains('TJ')) content.add(body);
  });

  final ops = RegExp(r'/(F\d+) [\d.]+ Tf|\[([^\]]*)\]\s*TJ');
  final part = RegExp(r'<([0-9A-Fa-f]*)>|\(((?:\\.|[^\\)])*)\)');
  final out = <String>[];
  for (final stream in content) {
    Map<int, int>? cmap;
    for (final m in ops.allMatches(stream)) {
      if (m.group(1) != null) {
        cmap = fontCmaps[names[m.group(1)!]];
        continue;
      }
      final buf = StringBuffer();
      for (final p in part.allMatches(m.group(2)!)) {
        final hex = p.group(1);
        if (hex != null) {
          for (var i = 0; i + 4 <= hex.length; i += 4) {
            final code = int.parse(hex.substring(i, i + 4), radix: 16);
            buf.writeCharCode(cmap?[code] ?? 0xFFFD);
          }
        } else {
          buf.write(
            p.group(2)!.replaceAllMapped(RegExp(r'\\(.)'), (e) => e.group(1)!),
          );
        }
      }
      out.add(buf.toString());
    }
  }
  return out.join(' ');
}

/// Object number -> body, found with indexOf (no regex over binary).
Map<String, String> _objects(String raw) {
  final out = <String, String>{};
  var at = 0;
  while (true) {
    final tag = raw.indexOf(' 0 obj', at);
    if (tag < 0) break;
    var start = tag;
    while (start > 0 && _isDigit(raw.codeUnitAt(start - 1))) {
      start--;
    }
    final end = raw.indexOf('endobj', tag);
    if (end < 0) break;
    if (start < tag) {
      out[raw.substring(start, tag)] = raw.substring(tag + 6, end);
    }
    at = end + 6;
  }
  return out;
}

bool _isDigit(int c) => c >= 0x30 && c <= 0x39;

Map<int, int> _cmap(String body) => {
  for (final m in RegExp(
    r'<([0-9A-Fa-f]{4})> <([0-9A-Fa-f]{4,})>',
  ).allMatches(body.substring(body.indexOf('beginbfchar'))))
    int.parse(m.group(1)!, radix: 16): int.parse(m.group(2)!, radix: 16),
};
