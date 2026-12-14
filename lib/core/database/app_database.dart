import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/heureka_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    SavedAtoms,
    SavedDiscoveries,
    DiscoveryLineages,
    AppPreferences,
    CachedRemotePacks,
    SyncStates,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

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
        }
        if (from < 3) {
          await m.addColumn(savedDiscoveries, savedDiscoveries.originType);
          await m.addColumn(savedDiscoveries, savedDiscoveries.sourcePackId);
          await m.addColumn(savedDiscoveries, savedDiscoveries.mutationsJson);
          await m.createTable(discoveryLineages);
          await m.createTable(appPreferences);
          await m.createIndex(idxSavedDiscoveriesCreatedAt);
          await m.createIndex(idxDiscoveryLineagesParentId);
        }
        if (from < 4) {
          await m.createTable(cachedRemotePacks);
          await m.createTable(syncStates);
          await m.createIndex(idxCachedRemotePacksKind);
        }
      },
    );
  }
}

QueryExecutor _openConnection() {
  return driftDatabase(name: 'heureka_db');
}
