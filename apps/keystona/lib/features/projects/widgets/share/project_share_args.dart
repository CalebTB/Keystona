import '../../models/project_photo.dart';
import '../../presenters/contractor_presenter.dart';
import '../../presenters/project_money.dart';
import '../../project_share_copy.dart';
import '../../providers/project_detail_data_provider.dart';

/// What the ProjectShare sheet needs to know about the finished project:
/// plain values, never the whole data object.
class ProjectShareArgs {
  const ProjectShareArgs({
    required this.projectId,
    required this.name,
    required this.meta,
    required this.companies,
    this.thumbUrl,
    this.totalText,
    this.beforePath,
    this.afterPath,
  });

  final String projectId;
  final String name;

  /// `FINISHED MAY 24 · $2,240 · 31 PHOTOS`.
  final String meta;
  final String? thumbUrl;

  /// `$2,240` for the cost switch line; null without a spend.
  final String? totalText;

  /// Companies for the "Who did the work" line.
  final List<String> companies;
  final String? beforePath;
  final String? afterPath;

  /// The picture option needs a finished pair.
  bool get hasPair => beforePath != null && afterPath != null;

  factory ProjectShareArgs.of(ProjectDoneData data) {
    final p = data.project;
    final end = p.actualEndDate ?? p.updatedAt;
    final spent = data.budget?.spent ?? p.actualSpent;
    final total = spent > 0 ? ProjectMoney.whole(spent) : null;
    final pair = data.pair;
    return ProjectShareArgs(
      projectId: p.id,
      name: p.name,
      meta: ProjectShareCopy.meta(
        ProjectMoney.shortDate(end).toUpperCase(),
        total,
        data.photoCount,
      ),
      thumbUrl: pair?.after.signedUrl,
      totalText: total,
      companies: [
        for (final c in data.contractors) ContractorPresenter.title(c),
      ],
      beforePath: pair == null ? null : _path(pair.before),
      afterPath: pair == null ? null : _path(pair.after),
    );
  }

  static String? _path(ProjectPhoto photo) =>
      photo.storagePath.isEmpty ? null : photo.storagePath;
}
