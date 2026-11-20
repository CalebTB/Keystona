import '../models/report_snapshot.dart';

/// A stable fingerprint of a snapshot's content (FNV-1a, 64 bit, as hex). The
/// date it was generated on is left out, so an unchanged record keeps the same
/// fingerprint from one day to the next.
abstract final class ReportFingerprint {
  static const int _offset = 0xcbf29ce484222325;
  static const int _prime = 0x100000001b3;

  static String of(ReportSnapshot s) {
    final text = s.copyWith(generatedOn: null).toString();
    var h = _offset;
    for (final unit in text.codeUnits) {
      h ^= unit;
      h = (h * _prime) & 0xFFFFFFFFFFFFFFFF;
    }
    return h.toUnsigned(64).toRadixString(16);
  }
}
