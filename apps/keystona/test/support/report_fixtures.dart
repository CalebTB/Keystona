import 'package:keystona/features/report/models/home_report.dart';
import 'package:keystona/features/report/models/report_config.dart';
import 'package:keystona/features/report/models/report_snapshot.dart';
import 'package:keystona/features/report/services/report_presets.dart';

/// Kit numbers (ReportPreview, Oct 5, 2026): 86% record, 23 of 47 entries with
/// proof, 41 of 47 tasks on time, $9,070 across 3 improvements, 6 systems rows.
abstract final class ReportFixtures {
  static const String propertyId = '11111111-1111-4111-8111-111111111111';
  static const String projectId = '22222222-2222-4222-8222-222222222222';
  static const String reportId = '33333333-3333-4333-8333-333333333333';
  static const String code = '7HX2Q';
  static const String token = 'AbCdEfGhIjKlMnOpQrStUv';

  static ReportConfig config(ReportPurpose purpose) =>
      ReportPresets.forPurpose(purpose);

  static Map<String, dynamic> _project(
    String id,
    String name,
    num? cost, {
    bool pair = true,
    bool ownerReported = false,
  }) => {
    'id': id,
    'name': name,
    'work_type': 'remodel',
    'status': 'completed',
    'started_on': '2026-04-19',
    'finished_on': '2026-05-24',
    'duration_days': 35,
    'cost': cost,
    'photo_count': pair ? 31 : 0,
    'pair': pair
        ? {'before_path': 'u/p/before.jpg', 'after_path': 'u/p/after.jpg'}
        : null,
    'contractors': ['Ridgeline Electric'],
    'phase_total': 5,
    'phase_done': 5,
    'docs': {
      'paid_lines': 4,
      'documented_lines': ownerReported ? 0 : 4,
      'has_permit': !ownerReported,
      'has_warranty': !ownerReported,
      'owner_reported': ownerReported,
    },
  };

  /// Raw `build_home_report` JSON. [withPairs] false drops the before/after.
  static Map<String, dynamic> homeJson(
    ReportPurpose purpose, {
    bool withPairs = true,
  }) {
    final cfg = config(purpose);
    final sec = cfg.sections;
    return {
      'version': 1,
      'kind': 'home',
      'generated_on': '2026-10-05',
      'config': cfg.toJson(),
      'property': {
        'street': '1428 Elm Hollow Ln',
        'city': 'Springfield',
        'state': 'AL',
        'zip': '35758',
        'property_type': 'single_family',
        'year_built': 1998,
        'square_feet': 2140,
        'bedrooms': 4,
        'bathrooms': 2.5,
        'climate_zone': 4,
        if (purpose == ReportPurpose.me && !cfg.privacy.hidePrice)
          'purchase_price': 412000,
      },
      'glance': {
        'record_percent': 86,
        'entries_total': 47,
        'entries_documented': 23,
        'tasks_total': 47,
        'tasks_on_time': 41,
        'improvements_count': 3,
        'improvements_spent': cfg.money == ReportMoney.none ? null : 9070,
        'warranties_active': 2,
        'suggestion': {
          'kind': 'system',
          'title': 'Roof install receipt',
          'date': '2012-06-01',
          'percent_after': 91,
        },
        'worth_knowing': [
          {
            'name': 'Water heater',
            'kind': 'system',
            'installed_year': 2014,
            'band': 'end_of_life',
            'life_used_pct': 92.5,
            'replacement_cost': 1650,
          },
        ],
      },
      'systems': sec.systems
          ? {
              'rows': [
                for (final r in const [
                  ['Furnace', 'Northline', 2021],
                  ['Central AC', 'Ridgeway', 2026],
                  ['Water heater', 'Calder', 2014],
                  ['Roof', 'Shingle', 2012],
                  ['Electrical panel', 'Square D', 1998],
                ])
                  {
                    'name': r[0],
                    'brand': r[1],
                    'installed_year': r[2],
                    'estimated': false,
                    'life_years': 15,
                    'life_used_pct': 40.0,
                    'band': 'plenty',
                    'upkeep_count': 4,
                    'serial': cfg.privacy.maskSerials ? '••••7719' : 'SN-AB-7719',
                  },
              ],
              'appliances': {
                'count': 6,
                'avg_age_years': 4.0,
                'warranties_active': 1,
              },
              'coming_up': [
                {'year': 2027, 'kind': 'replace', 'name': 'Water heater', 'cost': 1650},
              ],
            }
          : null,
      'improvements': sec.improvements
          ? {
              'items': [
                _project('p1', 'Kitchen remodel', 6450, pair: withPairs),
                _project('p2', 'Guest bath refresh', 2240, pair: withPairs),
                _project('p3', 'Fence repair', 380, pair: false, ownerReported: true),
              ],
            }
          : null,
      'log': sec.log
          ? {
              'entries': [
                {
                  'kind': 'task',
                  'date': '2026-04-02',
                  'title': 'Replace furnace filter',
                  'provider': null,
                  'cost': cfg.money == ReportMoney.every ? 24 : null,
                  'documented': true,
                },
              ],
            }
          : null,
      'belongings': sec.belongings
          ? {
              'rooms': [
                {
                  'room': 'Kitchen',
                  'items': [
                    {
                      'name': 'Refrigerator',
                      'brand': 'Frostline',
                      'model': 'FX-200',
                      'purchase_year': 2022,
                      'value': null,
                      'serial': '••••7719',
                      'photos': cfg.privacy.hideInteriorPhotos
                          ? <String>[]
                          : ['u/a/fridge.jpg'],
                    },
                  ],
                },
              ],
            }
          : null,
      'documents': {
        'mode': cfg.attachments.wire,
        'items': [
          {
            'id': 'd1',
            'title': 'Furnace warranty',
            'type': 'Warranty',
            'category': 'Warranties & Manuals',
            'date': '2021-11-02',
            'pages': 3,
            'mime_type': 'application/pdf',
          },
        ],
      },
      'emergency': sec.emergency
          ? {
              'shutoffs': [
                {'utility': 'water', 'location': 'Garage, left wall', 'valve_type': 'ball'},
              ],
              'contacts': [
                {'category': 'plumber', 'company': 'Calder Plumbing', 'name': null},
              ],
              'insurance': {
                'carrier': 'Summit Mutual',
                'policy_type': 'HO-3',
                'policy': '••••4421',
              },
            }
          : null,
    };
  }

  static ReportSnapshot home(ReportPurpose purpose, {bool withPairs = true}) =>
      ReportSnapshot.fromJson(homeJson(purpose, withPairs: withPairs));

  /// Raw `build_project_page` JSON.
  static Map<String, dynamic> projectJson({bool withPair = true}) => {
    'version': 1,
    'kind': 'project',
    'generated_on': '2026-10-05',
    'config': const ProjectPageConfig().toJson(),
    'property': {'city': 'Springfield', 'state': 'AL'},
    'project': _project(projectId, 'Guest bath refresh', null, pair: withPair),
  };

  static ReportSnapshot project({bool withPair = true}) =>
      ReportSnapshot.fromJson(projectJson(withPair: withPair));

  /// Raw row JSON as the publish RPC returns it.
  static Map<String, dynamic> rowJson({
    String kind = 'home',
    String? revokedAt,
    Map<String, dynamic>? snapshot,
  }) => {
    'id': reportId,
    'kind': kind,
    'property_id': propertyId,
    'project_id': kind == 'project' ? projectId : null,
    'code': code,
    'link_token': token,
    'purpose': 'sell',
    'mode': 'live',
    'expiry': 'days30',
    'closing_date': null,
    'expires_at': '2026-11-04T00:00:00Z',
    'revoked_at': revokedAt,
    'view_count': 3,
    'last_viewed_at': '2026-10-05T10:00:00Z',
    'snapshot_hash': 'abc123',
    'snapshot_built_at': '2026-10-05T09:00:00Z',
    'pdf_path': null,
    'pdf_pages': null,
    'pdf_bytes': null,
    'pdf_hash': null,
    'pdf_stale': false,
    'updated_at': '2026-10-05T09:00:00Z',
    'snapshot': ?snapshot,
  };

  static HomeReport row({String kind = 'home', String? revokedAt}) =>
      HomeReport.fromJson(rowJson(kind: kind, revokedAt: revokedAt));
}
