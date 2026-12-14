import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/pack_manifest.dart';
import '../../domain/entities/universe_pack.dart';
import '../parsers/pack_manifest_parser.dart';
import '../parsers/universe_pack_parser.dart';

class CachedSyncState {
  const CachedSyncState({
    required this.endpoint,
    this.etag,
    this.manifest,
    this.lastSyncedAt,
  });

  final String endpoint;
  final String? etag;
  final PackManifest? manifest;
  final DateTime? lastSyncedAt;
}

class StoredRemotePack {
  const StoredRemotePack({
    required this.pack,
    this.etag,
    this.checksumSha256,
    this.targetBasePackId,
    required this.syncedAt,
  });

  final UniversePack pack;
  final String? etag;
  final String? checksumSha256;
  final String? targetBasePackId;
  final DateTime syncedAt;
}

/// Local Drift v4 store for validated remote manifests and delta packs.
class LocalPackCacheStore {
  LocalPackCacheStore(
    this._db, {
    this.manifestParser = const PackManifestParser(),
    this.packParser = const UniversePackParser(),
  });

  final AppDatabase _db;
  final PackManifestParser manifestParser;
  final UniversePackParser packParser;

  Future<CachedSyncState?> readSyncState(String endpoint) async {
    final row = await (_db.select(
      _db.syncStates,
    )..where((tbl) => tbl.endpoint.equals(endpoint))).getSingleOrNull();
    if (row == null) return null;

    PackManifest? manifest;
    final raw = row.manifestJson;
    if (raw != null && raw.trim().isNotEmpty) {
      try {
        manifest = manifestParser.parse(json.decode(raw));
      } catch (_) {
        manifest = null;
      }
    }

    return CachedSyncState(
      endpoint: row.endpoint,
      etag: row.etag,
      manifest: manifest,
      lastSyncedAt: row.lastSyncedAt,
    );
  }

  Future<void> saveSyncState({
    required String endpoint,
    String? etag,
    String? manifestJson,
    DateTime? syncedAt,
  }) async {
    await _db
        .into(_db.syncStates)
        .insert(
          SyncStatesCompanion.insert(
            endpoint: endpoint,
            etag: Value(etag),
            manifestJson: Value(manifestJson),
            lastSyncedAt: Value(syncedAt ?? DateTime.now()),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> saveCachedPack({
    required UniversePack pack,
    required String rawJson,
    String? etag,
    String? checksumSha256,
    String? targetBasePackId,
    DateTime? syncedAt,
  }) async {
    await _db
        .into(_db.cachedRemotePacks)
        .insert(
          CachedRemotePacksCompanion.insert(
            id: pack.id,
            kind: pack.kind.name,
            version: pack.version,
            etag: Value(etag),
            checksumSha256: Value(checksumSha256),
            targetBasePackId: Value(targetBasePackId),
            payloadJson: rawJson,
            syncedAt: Value(syncedAt ?? DateTime.now()),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<StoredRemotePack?> readCachedPack(String packId) async {
    final row = await (_db.select(
      _db.cachedRemotePacks,
    )..where((tbl) => tbl.id.equals(packId))).getSingleOrNull();
    if (row == null) return null;
    return _decodeRow(row);
  }

  Future<List<StoredRemotePack>> readAllCachedPacks() async {
    final rows = await _db.select(_db.cachedRemotePacks).get();
    final result = <StoredRemotePack>[];
    for (final row in rows) {
      final decoded = _decodeRow(row);
      if (decoded != null) result.add(decoded);
    }
    return List<StoredRemotePack>.unmodifiable(result);
  }

  Future<void> deleteCachedPack(String packId) async {
    await (_db.delete(
      _db.cachedRemotePacks,
    )..where((tbl) => tbl.id.equals(packId))).go();
  }

  StoredRemotePack? _decodeRow(CachedRemotePack row) {
    try {
      final pack = packParser.parse(json.decode(row.payloadJson));
      return StoredRemotePack(
        pack: pack,
        etag: row.etag,
        checksumSha256: row.checksumSha256,
        targetBasePackId: row.targetBasePackId,
        syncedAt: row.syncedAt,
      );
    } catch (_) {
      return null;
    }
  }
}
