/// One entry on an `ItemHistoryTimeline`.
class ItemTimelineRow {
  const ItemTimelineRow({
    required this.dateLabel,
    required this.title,
    this.subtitle,
    this.costLabel,
    this.hollow = false,
    this.entryId,
  });

  /// "OCT 2025".
  final String dateLabel;
  final String title;

  /// "Summit Heating & Air · receipt saved".
  final String? subtitle;

  /// "$129".
  final String? costLabel;

  /// A hollow dot marks where it all began (the install or purchase row).
  final bool hollow;

  /// The service-log entry behind this row; null for rows derived from the
  /// item's own install or purchase fields, which cannot be opened.
  final String? entryId;
}
