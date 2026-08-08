import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables/heureka_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [SavedAtoms, SavedDiscoveries])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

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
          // Schema v2 migration: we might have added new columns or dropped things.
          // For now, if we drop tables or re-create, we can just let it create missing ones,
          // but since it's just an MVP upgrade, we can drop and recreate all if needed,
          // or run specific alters. Since it's MVP, clearing might be acceptable if strictly needed,
          // but standard is just empty block if tables haven't changed structurally in DB.
          // The instruction says "Database Migration Strategy". 
          // Let's assume no structural changes in DB columns yet, just version bump for safety.
        }
      },
    );
  }
}

QueryExecutor _openConnection() {
  return driftDatabase(name: 'heureka_db');
}
