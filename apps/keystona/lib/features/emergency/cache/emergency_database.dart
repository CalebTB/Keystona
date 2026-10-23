import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

part 'emergency_database.g.dart';

// One table per entity. Rows keep the whole model as JSON in `payload` (the
// freezed models are the schema); the other columns are what we query by.

/// The property the cache belongs to.
@DataClassName('PropertyRow')
class PropertyRows extends Table {
  TextColumn get id => text()();
  TextColumn get address => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ShutoffRow')
class ShutoffRows extends Table {
  TextColumn get id => text()();
  TextColumn get utilityType => text()();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LocalShutoffRow')
class LocalShutoffRows extends Table {
  TextColumn get id => text()();
  TextColumn get shutoffId => text()();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Photo rows. [filePath] is the storage key; the downloaded file is keyed by
/// it, never by a signed URL.
@DataClassName('PhotoRow')
class PhotoRows extends Table {
  TextColumn get id => text()();
  TextColumn get shutoffId => text()();
  TextColumn get localId => text().nullable()();
  TextColumn get filePath => text()();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ContactRow')
class ContactRows extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('InsuranceRow')
class InsuranceRows extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Key/value facts about the cache: the owner user id and `lastSyncedAt`.
@DataClassName('MetaRow')
class MetaRows extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    PropertyRows,
    ShutoffRows,
    LocalShutoffRows,
    PhotoRows,
    ContactRows,
    InsuranceRows,
    MetaRows,
  ],
)
class EmergencyDatabase extends _$EmergencyDatabase {
  EmergencyDatabase(super.executor);

  /// The on-device database in the app documents directory.
  factory EmergencyDatabase.onDevice() => EmergencyDatabase(
        LazyDatabase(() async {
          final dir = await getApplicationDocumentsDirectory();
          return NativeDatabase.createInBackground(
            File('${dir.path}/$fileName'),
          );
        }),
      );

  static const String fileName = 'emergency_cache.sqlite';

  @override
  int get schemaVersion => 1;
}
