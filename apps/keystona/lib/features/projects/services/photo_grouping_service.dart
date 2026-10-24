import '../models/photo_pair.dart';
import '../models/project_journal_note.dart';
import '../models/project_phase.dart';
import '../models/project_photo.dart';
import '../photos_copy.dart';
import 'photo_format.dart';
import 'project_status_service.dart';

/// How a phase stands in the grid (dot color).
enum PhotoPhaseTone { now, done, next }

/// One phase block of the grid.
class PhotoSection {
  const PhotoSection({
    required this.id,
    required this.title,
    required this.tone,
    required this.range,
    required this.photos,
    this.startsOn,
  });

  /// Phase id, or null for photos that belong to no phase.
  final String? id;
  final String title;
  final PhotoPhaseTone tone;

  /// `SEP 28 – NOW · 10`, or `STARTS OCT 26` for a phase with no photos.
  final String range;
  final List<ProjectPhoto> photos;
  final DateTime? startsOn;

  bool get isEmpty => photos.isEmpty;
}

/// One day of the timeline.
class PhotoDay {
  const PhotoDay({
    required this.date,
    required this.dayNumber,
    required this.note,
    required this.meta,
    required this.tone,
    required this.photos,
  });

  final DateTime date;
  final int dayNumber;
  final String? note;
  final String meta;
  final PhotoPhaseTone tone;
  final List<ProjectPhoto> photos;

  String get dateLine => '${PhotoFormat.date(date)} · DAY $dayNumber';
}

/// One card of the pairs view and one page of PhotoCompare.
class PairRow {
  const PairRow({
    required this.pair,
    required this.before,
    required this.after,
    required this.name,
    required this.beforeDay,
    required this.afterDay,
    required this.gapDays,
    required this.meta,
    required this.beforeDate,
    required this.afterDate,
  });

  final PhotoPair pair;
  final ProjectPhoto before;
  final ProjectPhoto? after;
  final String name;
  final int beforeDay;
  final int? afterDay;
  final int? gapDays;
  final String meta;
  final DateTime beforeDate;
  final DateTime? afterDate;

  bool get isPending => after == null;

  /// `AUG 31 · DEMO & PREP  →  OCT 3 · TILE & FIXTURES` (PhotoCompare).
  String compareMeta(String Function(ProjectPhoto) phaseOf) {
    final b = '${PhotoFormat.date(beforeDate)} · ${phaseOf(before)}';
    final a = after;
    if (a == null) return b;
    return '$b  →  ${PhotoFormat.date(afterDate!)} · ${phaseOf(a)}';
  }
}

/// Pure grouping of photos for the grid, pairs and timeline views.
abstract final class PhotoGroupingService {
  /// DAY 1: the project start, else the first photo.
  static DateTime projectStart({
    DateTime? actualStart,
    DateTime? plannedStart,
    required List<ProjectPhoto> photos,
  }) {
    final start = actualStart ?? plannedStart;
    if (start != null) return PhotoFormat.dayOf(start);
    if (photos.isEmpty) return PhotoFormat.dayOf(DateTime.now());
    return PhotoFormat.dayOf(
      photos.map((p) => p.date).reduce((a, b) => a.isBefore(b) ? a : b),
    );
  }

  static PhotoPhaseTone _tone(String status) => switch (status) {
        'in_progress' => PhotoPhaseTone.now,
        'completed' => PhotoPhaseTone.done,
        _ => PhotoPhaseTone.next,
      };

  /// Phase name in capitals, or [PhotosCopy.noPhase].
  static String phaseName(String? phaseId, List<ProjectPhase> phases) {
    for (final p in phases) {
      if (p.id == phaseId) return p.name.toUpperCase();
    }
    return PhotosCopy.noPhase;
  }

  /// Grid sections, newest phase first. Skipped phases without photos are
  /// left out; photos with no phase come last.
  static List<PhotoSection> sections(
    List<ProjectPhoto> photos,
    List<ProjectPhase> phases,
  ) {
    final live = ProjectStatusService.live(phases);
    final byPhase = <String?, List<ProjectPhoto>>{};
    for (final p in photos) {
      final known = live.any((ph) => ph.id == p.phaseId);
      (byPhase[known ? p.phaseId : null] ??= []).add(p);
    }
    final out = <PhotoSection>[];
    for (final phase in live.reversed) {
      final list = byPhase[phase.id] ?? const <ProjectPhoto>[];
      if (list.isEmpty && phase.status == 'cancelled') continue;
      final tone = _tone(phase.status);
      final start = phase.plannedStartDate ?? phase.actualStartDate;
      out.add(PhotoSection(
        id: phase.id,
        title: phase.name.toUpperCase() +
            (tone == PhotoPhaseTone.now ? ' · ${PhotosCopy.now}' : ''),
        tone: tone,
        range: _rangeLine(list, tone, start),
        photos: list,
        startsOn: start,
      ));
    }
    final loose = byPhase[null];
    if (loose != null && loose.isNotEmpty) {
      out.add(PhotoSection(
        id: null,
        title: PhotosCopy.noPhase,
        tone: PhotoPhaseTone.done,
        range: _rangeLine(loose, PhotoPhaseTone.done, null),
        photos: loose,
      ));
    }
    return out;
  }

  static String _rangeLine(
    List<ProjectPhoto> list,
    PhotoPhaseTone tone,
    DateTime? start,
  ) {
    if (list.isEmpty) {
      return start == null ? '' : 'STARTS ${PhotoFormat.date(start)}';
    }
    final dates = list.map((p) => p.date).toList()..sort();
    final first = dates.first;
    final span = tone == PhotoPhaseTone.now
        ? '${PhotoFormat.date(first)} – NOW'
        : PhotoFormat.range(first, dates.last);
    return '$span · ${list.length}';
  }

  /// Timeline days, newest first. [notes] gives a day its title from the
  /// project journal (note title, else its first line) or a photo caption.
  static List<PhotoDay> days({
    required List<ProjectPhoto> photos,
    required List<ProjectPhase> phases,
    required List<PhotoPair> pairs,
    required List<ProjectJournalNote> notes,
    required DateTime start,
  }) {
    final byDay = <DateTime, List<ProjectPhoto>>{};
    for (final p in photos) {
      (byDay[PhotoFormat.dayOf(p.date)] ??= []).add(p);
    }
    final inPairs = <String>{
      for (final p in pairs) ...[p.beforePhotoId, ?p.afterPhotoId],
    };
    final keys = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final day in keys)
        _day(day, byDay[day]!, phases, inPairs, notes, start),
    ];
  }

  static PhotoDay _day(
    DateTime day,
    List<ProjectPhoto> list,
    List<ProjectPhase> phases,
    Set<String> inPairs,
    List<ProjectJournalNote> notes,
    DateTime start,
  ) {
    final names = <String>[];
    for (final p in list) {
      final n = phaseName(p.phaseId, phases);
      if (!names.contains(n)) names.add(n);
    }
    final used = list.where((p) => inPairs.contains(p.id)).length;
    final meta = [
      names.join(' / '),
      PhotosCopy.photosCount(list.length),
      if (used > 0) '$used USED IN PAIRS',
    ].join(' · ');
    final phaseId = list.first.phaseId;
    final status = phases
        .where((p) => p.id == phaseId)
        .map((p) => p.status)
        .firstOrNull;
    return PhotoDay(
      date: day,
      dayNumber: PhotoFormat.dayNumber(start, day),
      note: _dayNote(day, list, notes),
      meta: meta,
      tone: status == null ? PhotoPhaseTone.done : _tone(status),
      photos: list,
    );
  }

  static String? _dayNote(
    DateTime day,
    List<ProjectPhoto> list,
    List<ProjectJournalNote> notes,
  ) {
    for (final n in notes) {
      if (PhotoFormat.dayOf(n.noteDate) != day) continue;
      final t = n.title?.trim();
      if (t != null && t.isNotEmpty) return t;
      final line = n.content.trim().split('\n').first.trim();
      if (line.isNotEmpty) return line;
    }
    for (final p in list) {
      final c = p.caption?.trim();
      if (c != null && c.isNotEmpty) return c;
    }
    return null;
  }

  /// Pair rows for the pairs view; pairs whose before photo is gone are
  /// skipped.
  static List<PairRow> pairRows({
    required List<PhotoPair> pairs,
    required List<ProjectPhoto> photos,
    required List<ProjectPhase> phases,
    required DateTime start,
  }) {
    final byId = {for (final p in photos) p.id: p};
    final rows = <PairRow>[];
    for (final pair in pairs) {
      final before = byId[pair.beforePhotoId];
      if (before == null) continue;
      final after = pair.afterPhotoId == null ? null : byId[pair.afterPhotoId];
      final b = phaseName(before.phaseId, phases);
      final a = after == null ? null : phaseName(after.phaseId, phases);
      final meta = a == null || a == b ? b : '$b → $a';
      rows.add(PairRow(
        pair: pair,
        before: before,
        after: after,
        name: (pair.name?.trim().isNotEmpty ?? false)
            ? pair.name!.trim()
            : PhotosCopy.unnamedPair,
        beforeDay: PhotoFormat.dayNumber(start, before.date),
        afterDay:
            after == null ? null : PhotoFormat.dayNumber(start, after.date),
        gapDays: after == null
            ? null
            : PhotoFormat.daysBetween(before.date, after.date),
        meta: meta,
        beforeDate: before.date,
        afterDate: after?.date,
      ));
    }
    return rows;
  }

  /// Caption on a detail-panel tile: `BEFORE`, `TILE · TODAY`, `DEMO · DAY 3`.
  static String panelCaption(
    ProjectPhoto photo,
    List<ProjectPhase> phases,
    DateTime start,
    DateTime today,
  ) {
    if (photo.photoType == 'before') return PhotosCopy.before;
    final phase = phases.where((p) => p.id == photo.phaseId).firstOrNull;
    final short = phase?.name.split(' ').first.toUpperCase();
    final when = PhotoFormat.dayOf(photo.date) == PhotoFormat.dayOf(today)
        ? 'TODAY'
        : 'DAY ${PhotoFormat.dayNumber(start, photo.date)}';
    return short == null ? when : '$short · $when';
  }

  /// Photos that can be the after of [before]: taken after it.
  static bool canBeAfter(ProjectPhoto before, ProjectPhoto candidate) =>
      candidate.id != before.id &&
      PhotoFormat.dayOf(candidate.date)
          .isAfter(PhotoFormat.dayOf(before.date));

  /// "SAME SPOT?" suggestion: the same room tag as the before.
  static bool sameSpot(ProjectPhoto before, ProjectPhoto candidate) =>
      before.roomTag != null &&
      before.roomTag!.isNotEmpty &&
      before.roomTag == candidate.roomTag;
}
