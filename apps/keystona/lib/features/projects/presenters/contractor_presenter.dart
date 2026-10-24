import '../../emergency/presenters/contact_presenter.dart';
import '../models/project_contractor.dart';
import '../models/project_payment.dart';
import '../models/project_phase.dart';
import '../services/project_budget_service.dart';

/// What a contractor owes and has been paid on this project.
class ContractorMoney {
  const ContractorMoney({required this.total, required this.paid});

  /// The contract amount, else the sum of the scheduled payments.
  final double total;
  final double paid;

  bool get hasTotal => total > 0;
  bool get paidInFull => hasTotal && paid >= total;

  /// 0..1 for the bar.
  double get fraction =>
      hasTotal ? (paid / total).clamp(0.0, 1.0).toDouble() : 0;
}

/// Pure display rules for a [ProjectContractor] and its payments.
abstract final class ContractorPresenter {
  /// The company when there is one, else the person (same rule as the
  /// Emergency contact rows).
  static String title(ProjectContractor c) {
    final company = c.contactCompany?.trim();
    return (company != null && company.isNotEmpty) ? company : c.contactName;
  }

  /// The person to ask for; null unless a company is the title.
  static String? person(ProjectContractor c) {
    final company = c.contactCompany?.trim();
    if (company == null || company.isEmpty) return null;
    final name = c.contactName.trim();
    return (name.isEmpty || name == company) ? null : name;
  }

  static String initials(ProjectContractor c) =>
      ContactPresenter.initials(title(c));

  /// Total and paid for one contractor from its [payments].
  static ContractorMoney money(
    ProjectContractor c,
    Iterable<ProjectPayment> payments,
  ) {
    final mine = [
      for (final p in payments)
        if (p.projectContractorId == c.id) p,
    ];
    final scheduled = ProjectBudgetService.sum(mine.map((p) => p.amount));
    final paid = ProjectBudgetService.sum(
      mine.where((p) => p.isPaid).map((p) => p.amount),
    );
    final contract = c.contractAmount ?? 0;
    final total = contract > 0 ? contract : scheduled;
    return ContractorMoney(
      total: total,
      paid: mine.isEmpty ? (c.amountPaid ?? 0) : paid,
    );
  }

  /// Sums over every contractor of the project (list header).
  static ({double contracted, double paid}) totals(
    Iterable<ProjectContractor> contractors,
    Iterable<ProjectPayment> payments,
  ) {
    final list = [
      for (final c in contractors) money(c, payments),
    ];
    return (
      contracted: ProjectBudgetService.sum(list.map((m) => m.total)),
      paid: ProjectBudgetService.sum(list.map((m) => m.paid)),
    );
  }

  /// The phase a contractor works on, or null.
  static ProjectPhase? phaseOf(
    ProjectContractor c,
    Iterable<ProjectPhase> phases,
  ) {
    final id = c.phaseId;
    if (id == null) return null;
    for (final p in phases) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Payments of one contractor, due date first (undated last).
  static List<ProjectPayment> paymentsOf(
    ProjectContractor c,
    Iterable<ProjectPayment> payments,
  ) =>
      [
        for (final p in payments)
          if (p.projectContractorId == c.id) p,
      ]..sort((a, b) {
          final ad = a.dueOn ?? a.paidOn;
          final bd = b.dueOn ?? b.paidOn;
          if (ad == null && bd == null) return a.createdAt.compareTo(b.createdAt);
          if (ad == null) return 1;
          if (bd == null) return -1;
          return ad.compareTo(bd);
        });

  /// The next payment still to make (the "balance" button's target).
  static ProjectPayment? nextUnpaid(Iterable<ProjectPayment> sorted) {
    for (final p in sorted) {
      if (!p.isPaid) return p;
    }
    return null;
  }

  /// True when the contractor's phase is finished.
  static bool isDone(ProjectContractor c, Iterable<ProjectPhase> phases) =>
      phaseOf(c, phases)?.status == 'completed';

  /// "ON SITE TODAY": the phase is under way (or unset) and the free-text
  /// [ProjectContractor.siteDays] names today's weekday ("Mon – Thu",
  /// "Tue, Fri", "Weekdays").
  static bool onSiteToday(
    ProjectContractor c,
    Iterable<ProjectPhase> phases,
    DateTime today,
  ) {
    final phase = phaseOf(c, phases);
    if (phase != null && phase.status != 'in_progress') return false;
    return SiteDays.includes(c.siteDays, today);
  }

  /// The contractor to ask for a rating: the first whose phase is done and
  /// that has no rating yet, or [keep] (rated a moment ago, still editable).
  static ProjectContractor? ratingPrompt(
    Iterable<ProjectContractor> contractors,
    Iterable<ProjectPhase> phases, {
    String? keep,
  }) {
    for (final c in contractors) {
      if (c.id == keep) return c;
    }
    for (final c in contractors) {
      if (c.rating == null && isDone(c, phases)) return c;
    }
    return null;
  }

  /// `2 · MIKE'S TILE & BATH, J&R PLUMBING` for the project's More row;
  /// null when nobody is on the job.
  static String? panelSummary(Iterable<ProjectContractor> contractors) {
    final list = contractors.toList();
    if (list.isEmpty) return null;
    return '${list.length} · ${list.map(title).join(', ').toUpperCase()}';
  }
}

/// Reads a free-text weekday list.
abstract final class SiteDays {
  static const _names = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

  /// Weekday index 0 (Mon) .. 6 (Sun) of a token, or null.
  static int? _index(String token) {
    final t = token.trim().toLowerCase();
    if (t.length < 3) return null;
    final i = _names.indexOf(t.substring(0, 3));
    return i < 0 ? null : i;
  }

  /// Whether [text] names the weekday of [today]. Understands "Mon – Thu",
  /// "Mon-Fri", "Mon, Wed", "Weekdays", "Daily" and "Every day".
  static bool includes(String? text, DateTime today) {
    final raw = text?.trim().toLowerCase();
    if (raw == null || raw.isEmpty) return false;
    final weekday = today.weekday - 1;
    if (raw.contains('daily') || raw.contains('every day')) return true;
    if (raw.contains('weekday')) return weekday <= 4;
    if (raw.contains('weekend')) return weekday >= 5;
    for (final part in raw.split(RegExp(r'[,;&/]|\band\b'))) {
      final ends = part.split(RegExp(r'[–—-]|\bto\b|\bthrough\b|\bthru\b'));
      if (ends.length == 2) {
        final from = _index(ends[0]);
        final to = _index(ends[1]);
        if (from != null && to != null) {
          final inside = from <= to
              ? weekday >= from && weekday <= to
              : weekday >= from || weekday <= to;
          if (inside) return true;
          continue;
        }
      }
      if (_index(part) == weekday) return true;
    }
    return false;
  }
}
