import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_toggle_row.dart';
import 'package:keystona/features/projects/project_share_copy.dart';
import 'package:keystona/features/projects/providers/project_share_providers.dart';
import 'package:keystona/features/projects/widgets/share/project_share_args.dart';
import 'package:keystona/features/projects/widgets/share/project_share_body.dart';
import 'package:keystona/features/report/models/home_report.dart';
import 'package:keystona/features/report/models/report_config.dart';
import 'package:keystona/features/report/providers/report_providers.dart';
import 'package:keystona/features/report/services/pair_image_composer.dart';
import 'package:keystona/features/report/services/project_photo_loader.dart';
import 'package:keystona/features/report/services/project_share_launcher.dart';
import 'package:keystona/features/report/services/project_share_service.dart';
import 'package:keystona/services/providers/service_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_report_repository.dart';
import '../../support/report_fixtures.dart';
import '../../support/responsive_harness.dart';

class _Launcher implements ProjectShareLauncher {
  final links = <Uri>[];
  final images = <String>[];

  @override
  Future<void> shareLink(Uri link, {Rect? origin}) async => links.add(link);

  @override
  Future<void> shareImage(
    Uint8List png,
    String fileName, {
    Rect? origin,
  }) async => images.add(fileName);
}

class _Repo extends FakeReportRepository {
  @override
  Future<HomeReport> publishProject({
    required String projectId,
    required ProjectPageConfig config,
    ReportExpiry expiry = ReportExpiry.days30,
    DateTime? closingDate,
  }) async {
    projectPublishes.add(config);
    return activeProject = HomeReport.fromJson(
      ReportFixtures.rowJson(
        kind: 'project',
        snapshot: ReportFixtures.projectJson(),
      ),
    );
  }
}

class _Service extends ProjectShareService {
  _Service(_Repo repo)
    : super(
        repository: repo,
        photos: ProjectPhotoLoader(sign: (_) async => {}),
        render: (_, _) async => Uint8List.fromList([1]),
      );

  int composed = 0;

  @override
  Future<ComposedPair?> composePair({
    required String projectId,
    required String beforePath,
    required String afterPath,
    required String beforeLabel,
    required String afterLabel,
  }) async {
    composed++;
    return ComposedPair(png: Uint8List.fromList([1]), width: 1, height: 1);
  }
}

const _pair = ProjectShareArgs(
  projectId: ReportFixtures.projectId,
  name: 'Guest bath refresh',
  meta: 'FINISHED MAY 24 · \$2,240 · 31 PHOTOS',
  companies: ['Ridgeline Electric'],
  totalText: '\$2,240',
  beforePath: 'u/p/${ReportFixtures.projectId}/b.jpg',
  afterPath: 'u/p/${ReportFixtures.projectId}/a.jpg',
);

const _noPair = ProjectShareArgs(
  projectId: ReportFixtures.projectId,
  name: 'Guest bath refresh',
  meta: 'FINISHED MAY 24',
  companies: [],
);

class _Rig {
  final repo = _Repo();
  late final service = _Service(repo);
  final launcher = _Launcher();
}

Widget Function(Widget) _scope(_Rig rig, {required bool premium}) =>
    (child) => ProviderScope(
      overrides: [
        reportRepositoryProvider.overrideWithValue(rig.repo),
        projectShareServiceProvider.overrideWithValue(rig.service),
        projectShareLauncherProvider.overrideWithValue(rig.launcher),
        isPremiumProvider.overrideWithValue(premium),
        isOnlineProvider.overrideWith((ref) => Stream.value(true)),
      ],
      child: child,
    );

Widget _sheet(ProjectShareArgs args) => Scaffold(
  body: SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: ProjectShareBody(args: args),
  ),
);

Future<void> _open(
  WidgetTester t,
  _Rig rig, {
  ProjectShareArgs args = _pair,
  bool premium = true,
  TestViewport? viewport,
}) async {
  await pumpScreen(
    t,
    () => _sheet(args),
    viewport: viewport ?? kViewports[1],
    wrap: _scope(rig, premium: premium),
  );
  await t.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testResponsive(
    'ProjectShare lays out',
    () => _sheet(_pair),
    wrap: _scope(_Rig(), premium: true),
  );

  testWidgets('three options, switches at the right edge, labels left', (
    t,
  ) async {
    await _open(t, _Rig());
    for (final title in [
      ProjectShareCopy.pageTitle,
      ProjectShareCopy.pairTitle,
      ProjectShareCopy.reportTitle,
    ]) {
      expect(find.text(title), findsOneWidget);
    }
    final width = kViewports[1].size.width;
    final switchRight = t.getTopRight(find.byType(AuroraSwitch).first).dx;
    expect(switchRight, greaterThan(width * 0.8));
    expect(
      t.getTopLeft(find.text(ProjectShareCopy.costTitle)).dx,
      lessThan(width * 0.2),
    );
    expect(find.byType(AuroraSwitch), findsNWidgets(3));
    final cta = t.getSize(
      find.text(ProjectShareCopy.copyLink).hitTestable().first,
    );
    expect(cta.width, lessThan(width));
    expect(find.text(ProjectShareCopy.copyLink), findsOneWidget);
  });

  testWidgets('the image option is disabled without a finished pair', (
    t,
  ) async {
    await _open(t, _Rig(), args: _noPair);
    expect(find.text(ProjectShareCopy.pairDisabledSub), findsOneWidget);
    await t.tap(find.text(ProjectShareCopy.pairTitle));
    await t.pump();
    // Still on the page option: the SHOW group and "Copy link" remain.
    expect(find.text(ProjectShareCopy.showEyebrow), findsOneWidget);
    expect(find.text(ProjectShareCopy.copyLink), findsOneWidget);
  });

  testWidgets('each option has its own CTA and its own controls', (t) async {
    await _open(t, _Rig());
    await t.tap(find.text(ProjectShareCopy.pairTitle));
    await t.pump();
    expect(find.text(ProjectShareCopy.shareImage), findsOneWidget);
    expect(find.text(ProjectShareCopy.showEyebrow), findsNothing);
    await t.tap(find.text(ProjectShareCopy.reportTitle));
    await t.pump();
    expect(find.text(ProjectShareCopy.openReport), findsOneWidget);
    expect(find.text(ProjectShareCopy.reportNote), findsOneWidget);
  });

  testWidgets('defaults: cost off, who on, next-time notes off', (t) async {
    final rig = _Rig();
    await _open(t, rig);
    await t.tap(find.text(ProjectShareCopy.copyLink));
    await t.pumpAndSettle();
    final sent = rig.repo.projectPublishes.single;
    expect(sent.showCost, isFalse);
    expect(sent.showContractors, isTrue);
    expect(sent.showNextTime, isFalse);
    expect(rig.repo.attaches, hasLength(1));
    expect(
      rig.launcher.links.single.toString(),
      endsWith(ReportFixtures.token),
    );
  });

  testWidgets('a switch changes what is published', (t) async {
    final rig = _Rig();
    await _open(t, rig);
    await t.tap(find.byType(AuroraSwitch).first);
    await t.pump();
    await t.tap(find.text(ProjectShareCopy.copyLink));
    await t.pumpAndSettle();
    expect(rig.repo.projectPublishes.single.showCost, isTrue);
  });

  testWidgets('free plan: the link opens the upgrade sheet, nothing is made', (
    t,
  ) async {
    final rig = _Rig();
    await _open(t, rig, premium: false);
    await t.tap(find.text(ProjectShareCopy.copyLink));
    await t.pumpAndSettle();
    expect(find.text(ProjectShareCopy.linkGate.headline), findsOneWidget);
    expect(rig.repo.projectPublishes, isEmpty);
    expect(rig.launcher.links, isEmpty);
  });

  testWidgets('free plan can still share the image', (t) async {
    final rig = _Rig();
    await _open(t, rig, premium: false);
    await t.tap(find.text(ProjectShareCopy.pairTitle));
    await t.pump();
    await t.tap(find.text(ProjectShareCopy.shareImage));
    await t.pumpAndSettle();
    expect(rig.service.composed, 1);
    expect(rig.launcher.images, hasLength(1));
  });

  testWidgets('an active link shows Turn off at the right edge', (t) async {
    final rig = _Rig();
    rig.repo.activeProject = ReportFixtures.row(kind: 'project');
    await _open(t, rig);
    final off = find.text(ProjectShareCopy.turnOff);
    expect(off, findsOneWidget);
    expect(t.getTopRight(off).dx, greaterThan(kViewports[1].size.width * 0.8));
    await t.tap(off);
    await t.pumpAndSettle();
    expect(rig.repo.revokes, [ReportFixtures.reportId]);
    expect(find.text(ProjectShareCopy.turnOff), findsNothing);
  });
}
