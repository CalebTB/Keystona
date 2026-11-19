import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/upgrade_sheet.dart';
import 'package:keystona/features/documents/categories_copy.dart';
import 'package:keystona/features/documents/docs_copy.dart';
import 'package:keystona/features/emergency/contacts_copy.dart';
import 'package:keystona/features/home_profile/home_followup_copy.dart';
import 'package:keystona/features/home_profile/item_copy.dart';
import 'package:keystona/features/projects/projects_copy.dart';
import 'package:keystona/features/subscription/models/free_limits.dart';

void main() {
  final gates = <String, UpgradeSheetConfig>{
    'documents full': DocsCopy.limitSheet,
    'smart scan': DocsCopy.smartScanSheet,
    'full-text search': DocsCopy.fullTextSearchSheet,
    'custom categories': CategoriesCopy.premiumSheet,
    'projects': ProjectsCopy.limitSheet,
    'contacts': ContactsCopy.limitSheet,
    'pins': ContactsCopy.pinSheet,
    'item photos': ItemCopy.photoLimitSheet,
    'set-aside plan': HomeFollowupCopy.upgradeSheet,
  };

  group('every gate speaks the TierLimit shape', () {
    gates.forEach((name, config) {
      test('$name: eyebrow, headline, body and button are filled in', () {
        expect(config.eyebrow, startsWith('FREE PLAN · '));
        expect(config.eyebrow, config.eyebrow.toUpperCase());
        expect(config.headline.trim(), isNotEmpty);
        expect(config.body.trim(), isNotEmpty);
        expect(config.ctaLabel, endsWith('with Premium'));
      });
    });

    test('each gate has its own throttle key', () {
      final keys = gates.values.map((c) => c.triggerKey).toList();
      expect(keys.toSet().length, keys.length);
    });
  });

  group('numbers come from FreeLimits', () {
    test('count gates print N OF N from the constants', () {
      expect(
        DocsCopy.limitSheet.eyebrow,
        'FREE PLAN · ${FreeLimits.documents} OF ${FreeLimits.documents} '
        'DOCUMENTS',
      );
      expect(
        ProjectsCopy.limitSheet.eyebrow,
        'FREE PLAN · ${FreeLimits.projects} OF ${FreeLimits.projects} PROJECTS',
      );
      expect(
        ContactsCopy.limitSheet.eyebrow,
        'FREE PLAN · ${FreeLimits.contacts} OF ${FreeLimits.contacts} CONTACTS',
      );
      expect(
        ContactsCopy.pinSheet.eyebrow,
        'FREE PLAN · ${FreeLimits.pins} OF ${FreeLimits.pins} PINNED',
      );
      expect(
        ItemCopy.photoLimitSheet.eyebrow,
        'FREE PLAN · ${FreeLimits.itemPhotos} OF ${FreeLimits.itemPhotos} '
        'PHOTOS',
      );
    });

    test('the free caps are the decided ones', () {
      expect(FreeLimits.documents, 25);
      expect(FreeLimits.projects, 2);
    });
  });

  test('projects: 2 in TOTAL, no claim that finished ones are free', () {
    final text = '${ProjectsCopy.limitSheet.headline} '
            '${ProjectsCopy.limitSheet.body}'
        .toLowerCase();
    expect(text, isNot(contains('finished projects don')));
    expect(text, isNot(contains('archive')));
    expect(text, contains('finished ones included'));
  });

  test('smart scan gates documents, receipts and insurance; label scan is free',
      () {
    expect(DocsCopy.smartScanSheet.eyebrow, contains('SMART SCAN'));
    expect(DocsCopy.smartScanSheet.body.toLowerCase(), isNot(contains('label')));
  });
}
