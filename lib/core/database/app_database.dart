import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables/heureka_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [SavedAtoms, SavedDiscoveries])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          // The archived v1 generated schema in heureka_full_review.txt contains
          // exactly the same columns and serialization as v2. Version 2 was a
          // metadata-only bump, so preserving every row requires no SQL changes.
          // test/constellation_repository_test.dart creates that v1 schema and
          // proves it remains readable after this upgrade.
        }
      },
    );
  }
}

QueryExecutor _openConnection() {
  return driftDatabase(name: 'heureka_db');
}
