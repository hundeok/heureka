import 'package:drift/drift.dart';

class SavedAtoms extends Table {
  TextColumn get id => text()();
  TextColumn get label => text()();
  TextColumn get summary => text()();
  TextColumn get category => text()();
  TextColumn get rarity => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@TableIndex(name: 'idx_saved_discoveries_created_at', columns: {#createdAt})
class SavedDiscoveries extends Table {
  TextColumn get id => text()();
  TextColumn get atomIdsJson => text()(); // JSON string list
  TextColumn get title => text()();
  TextColumn get pitch => text()();
  TextColumn get whyItWorks => text()();
  TextColumn get tagsJson => text()(); // JSON string list
  TextColumn get possibleFormsJson => text()(); // JSON string list
  RealColumn get noveltyScore => real()();
  RealColumn get feasibilityScore => real()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  // Schema v3 additions (lossless defaults for v1/v2 rows)
  TextColumn get originType => text().withDefault(const Constant('curated'))();
  TextColumn get sourcePackId => text().nullable()();
  TextColumn get mutationsJson => text().withDefault(const Constant('[]'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@TableIndex(
  name: 'idx_discovery_lineages_parent_id',
  columns: {#parentDiscoveryId},
)
class DiscoveryLineages extends Table {
  TextColumn get discoveryId => text()();
  TextColumn get parentDiscoveryId => text().nullable()();
  TextColumn get originType => text()();
  TextColumn get mutationAxis => text().nullable()();
  TextColumn get sourcePackId => text().nullable()();
  IntColumn get generation => integer().withDefault(const Constant(1))();
  TextColumn get ancestorAtomIdsJson =>
      text().withDefault(const Constant('[]'))();
  DateTimeColumn get recordedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {discoveryId};
}

class AppPreferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@TableIndex(name: 'idx_cached_remote_packs_kind', columns: {#kind})
class CachedRemotePacks extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get version => text()();
  TextColumn get etag => text().nullable()();
  TextColumn get checksumSha256 => text().nullable()();
  TextColumn get targetBasePackId => text().nullable()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get syncedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SyncStates extends Table {
  TextColumn get endpoint => text()();
  TextColumn get etag => text().nullable()();
  TextColumn get manifestJson => text().nullable()();
  DateTimeColumn get lastSyncedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {endpoint};
}
