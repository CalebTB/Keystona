import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/features/projects/models/photo_pair.dart';
import 'package:keystona/features/projects/models/project.dart';
import 'package:keystona/features/projects/models/project_phase.dart';
import 'package:keystona/features/projects/models/project_photo.dart';
import 'package:keystona/features/projects/providers/photo_capture_provider.dart';
import 'package:keystona/features/projects/providers/project_notes_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_phases_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_photos_repository_provider.dart';
import 'package:keystona/features/projects/providers/projects_repository_provider.dart';
import 'package:keystona/features/projects/services/photo_capture_service.dart';
import 'package:keystona/services/providers/service_providers.dart';

import '../../../support/fake_projects_repositories.dart';
import '../../../support/responsive_harness.dart';

const kPid = 'p1';
final _t = DateTime(2026, 10, 24);

Project kProject() => Project(
      id: kPid,
      propertyId: 'property-1',
      userId: 'user-1',
      name: 'Bath renovation',
      projectType: 'bathroom_remodel',
      status: 'in_progress',
      actualStartDate: DateTime(2026, 8, 31),
      createdAt: _t,
      updatedAt: _t,
    );

ProjectPhase kPhase(String id, String name, String status, int order) =>
    ProjectPhase(
      id: id,
      projectId: kPid,
      userId: 'user-1',
      name: name,
      status: status,
      sortOrder: order,
      createdAt: _t,
      updatedAt: _t,
    );

final kPhases = [
  kPhase('demo', 'Demo & prep', 'completed', 1),
  kPhase('plumb', 'Plumbing rough-in', 'completed', 2),
  kPhase('tile', 'Tile & fixtures', 'in_progress', 3),
  kPhase('paint', 'Paint & trim', 'planning', 4),
];

ProjectPhoto kPhoto(
  String id,
  DateTime day, {
  String phase = 'demo',
  String type = 'progress',
  String? caption,
}) =>
    ProjectPhoto(
      id: id,
      projectId: kPid,
      storagePath: 'u/p/$kPid/$id.jpg',
      thumbnailPath: 'u/p/$kPid/thumb_$id.jpg',
      photoType: type,
      phaseId: phase,
      caption: caption,
      takenAt: day,
      createdAt: day,
    );

PhotoPair kPair(String id, String before, String? after, {String? name}) =>
    PhotoPair(
      id: id,
      projectId: kPid,
      userId: 'user-1',
      beforePhotoId: before,
      afterPhotoId: after,
      name: name,
      createdAt: _t,
      updatedAt: _t,
    );

/// Fakes shared by the photo tests.
class PhotosHarness {
  PhotosHarness({List<ProjectPhoto>? photos, List<PhotoPair>? pairs})
      : photosRepo = FakeProjectPhotosRepository(
          photos: photos ?? defaultPhotos(),
          pairs: pairs ?? [],
        ),
        projectsRepo = FakeProjectsRepository(projects: [kProject()]),
        phasesRepo = FakeProjectPhasesRepository(phases: kPhases);

  final FakeProjectPhotosRepository photosRepo;
  final FakeProjectsRepository projectsRepo;
  final FakeProjectPhasesRepository phasesRepo;
  final capture = FakeCapture();
  bool online = true;

  static List<ProjectPhoto> defaultPhotos() => [
        kPhoto('a1', DateTime(2026, 8, 31), type: 'before'),
        kPhoto('a2', DateTime(2026, 9, 2)),
        kPhoto('b1', DateTime(2026, 9, 8), phase: 'plumb'),
        kPhoto('c1', DateTime(2026, 10, 1), phase: 'tile'),
        kPhoto('c2', DateTime(2026, 10, 3), phase: 'tile', type: 'after'),
      ];

  List<Override> get overrides => [
        projectProviderOverride(photosRepo),
        projectsRepositoryProvider.overrideWithValue(projectsRepo),
        projectPhasesRepositoryProvider.overrideWithValue(phasesRepo),
        projectNotesRepositoryProvider.overrideWithValue(FakeProjectNotesRepository()),
        photoCaptureServiceProvider.overrideWithValue(capture),
        isOnlineProvider.overrideWith((ref) => Stream.value(online)),
      ];

  Override projectProviderOverride(FakeProjectPhotosRepository r) =>
      projectPhotosRepositoryProvider.overrideWithValue(r);
}

class FakeCapture implements PhotoCaptureService {
  CapturedPhoto? next;
  int cameraCalls = 0;

  CapturedPhoto _shot() => next ??
      CapturedPhoto(
        bytes: Uint8List.fromList([1, 2, 3]),
        fileName: 'shot.jpg',
        takenAt: DateTime(2026, 10, 24),
      );

  @override
  Future<CapturedPhoto?> fromCamera() async {
    cameraCalls++;
    return _shot();
  }

  @override
  Future<CapturedPhoto?> fromLibrary() async => _shot();
}

/// Pumps [screen] inside a GoRouter (so `context.pop` / `push` work) with the
/// harness's providers; `/screen` is on top of a "home" page and pairs routes
/// are stubs that show their path.
Future<GoRouter> pumpPhotos(
  WidgetTester tester,
  PhotosHarness harness,
  Widget screen, {
  TestViewport? viewport,
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = (viewport ?? kViewports[1]).size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('home'))),
      GoRoute(path: '/screen', builder: (_, _) => screen),
      GoRoute(
        path: '/projects/:projectId/photos/pairs/new',
        builder: (_, _) => const Scaffold(body: Text('new pair')),
      ),
      GoRoute(
        path: '/projects/:projectId/photos/pairs/:pairId',
        builder: (_, s) => Scaffold(body: Text('compare ${s.pathParameters['pairId']}')),
      ),
      GoRoute(
        path: '/projects/:projectId/photos/pairs/:pairId/edit',
        builder: (_, s) => Scaffold(body: Text('edit ${s.pathParameters['pairId']}')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: harness.overrides,
      child: MaterialApp.router(
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
      ),
    ),
  );
  unawaited(router.push('/screen'));
  await tester.pumpAndSettle();
  return router;
}
