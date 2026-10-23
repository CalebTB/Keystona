import '../models/breaker_entry.dart';

/// Area filter of the breaker map. A null [area] means "All".
class BreakerFilter {
  const BreakerFilter(this.breakers, {this.area});

  final List<BreakerEntry> breakers;
  final String? area;

  bool matches(BreakerEntry b) => area != null && b.area == area;

  /// "18 BREAKERS" for All, the match count otherwise.
  int get shown => area == null ? breakers.length : breakers.where(matches).length;
}
