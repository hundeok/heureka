import '../../domain/entities/pack_manifest.dart';
import '../../domain/entities/universe_pack.dart';
import '../../domain/repositories/universe_repository.dart';
import '../datasources/remote_pack_sync_datasource.dart';
import 'local_pack_cache_store.dart';

enum SyncOutcome { offlineUnconfigured, upToDate, synced, failedFallback }

class SyncReport {
  const SyncReport({
    required this.outcome,
    this.downloadedPackIds = const [],
    this.syncedAt,
    this.message,
  });

  final SyncOutcome outcome;
  final List<String> downloadedPackIds;
  final DateTime? syncedAt;
  final String? message;
}

/// Offline-first coordinator bridging bundled assets, Drift v4 local pack cache,
/// and Stage 2 remote manifest/delta-pack sync.
class UniverseSyncService {
  UniverseSyncService({
    required this.repository,
    required this.cacheStore,
    required this.remoteDataSource,
  });

  final UniverseRepository repository;
  final LocalPackCacheStore cacheStore;
  final RemotePackSyncDataSource remoteDataSource;

  bool get isRemoteConfigured => remoteDataSource.isConfigured;

  /// Hydrates previously synced packs from Drift v4 into [UniverseRepository]
  /// with zero network calls so offline startup stays instantaneous.
  Future<int> hydrateLocalCache() async {
    final cachedPacks = await cacheStore.readAllCachedPacks();
    for (final stored in cachedPacks) {
      repository.registerCachedPack(stored.pack.id, stored.pack);
    }
    if (remoteDataSource.isConfigured) {
      final syncState = await cacheStore.readSyncState(
        remoteDataSource.manifestEndpoint,
      );
      if (syncState?.manifest != null) {
        final merged = await _mergeWithBundledManifest(syncState!.manifest!);
        repository.registerCachedManifest(merged);
      }
    }
    return cachedPacks.length;
  }

  /// Synchronizes remote manifest and any new/updated packs using HTTP ETag
  /// conditional requests. Never throws into UI paths; failures preserve the
  /// existing local cache intact.
  Future<SyncReport> syncNow() async {
    if (!remoteDataSource.isConfigured) {
      return const SyncReport(
        outcome: SyncOutcome.offlineUnconfigured,
        message: 'Running offline with bundled Living Universe packs.',
      );
    }

    try {
      final previous = await cacheStore.readSyncState(
        remoteDataSource.manifestEndpoint,
      );
      final manifestFetch = await remoteDataSource.fetchManifest(
        ifNoneMatch: previous?.etag,
      );

      final now = DateTime.now();
      if (manifestFetch.notModified) {
        if (previous?.manifest != null) {
          final merged = await _mergeWithBundledManifest(previous!.manifest!);
          repository.registerCachedManifest(merged);
        }
        return SyncReport(
          outcome: SyncOutcome.upToDate,
          syncedAt: previous?.lastSyncedAt ?? now,
          message: 'Universe is up to date.',
        );
      }

      final remoteManifest = manifestFetch.manifest;
      if (remoteManifest == null || manifestFetch.rawJson == null) {
        return const SyncReport(
          outcome: SyncOutcome.failedFallback,
          message: 'Remote manifest could not be parsed; keeping local cache.',
        );
      }

      final downloadedIds = <String>[];
      for (final entry in remoteManifest.packs) {
        if (!entry.hasRemoteSource) continue;
        final existing = await cacheStore.readCachedPack(entry.id);
        final alreadyCurrent =
            existing != null &&
            existing.pack.version == entry.version &&
            (entry.etag == null || existing.etag == entry.etag);
        if (alreadyCurrent) {
          repository.registerCachedPack(existing.pack.id, existing.pack);
          continue;
        }

        final packFetch = await remoteDataSource.fetchPack(
          entry.remoteUrl!,
          ifNoneMatch: existing?.etag,
        );
        if (packFetch.notModified ||
            packFetch.pack == null ||
            packFetch.rawJson == null) {
          continue;
        }
        await cacheStore.saveCachedPack(
          pack: packFetch.pack!,
          rawJson: packFetch.rawJson!,
          etag: packFetch.etag ?? entry.etag,
          checksumSha256: entry.checksumSha256,
          targetBasePackId: entry.targetBasePackId,
          syncedAt: now,
        );
        repository.registerCachedPack(packFetch.pack!.id, packFetch.pack!);
        downloadedIds.add(packFetch.pack!.id);
      }

      await cacheStore.saveSyncState(
        endpoint: remoteDataSource.manifestEndpoint,
        etag: manifestFetch.etag,
        manifestJson: manifestFetch.rawJson,
        syncedAt: now,
      );
      final mergedManifest = await _mergeWithBundledManifest(remoteManifest);
      repository.registerCachedManifest(mergedManifest);

      return SyncReport(
        outcome: SyncOutcome.synced,
        downloadedPackIds: List<String>.unmodifiable(downloadedIds),
        syncedAt: now,
        message: downloadedIds.isEmpty
            ? 'Universe synced.'
            : 'Synced ${downloadedIds.length} fresh pack(s).',
      );
    } catch (_) {
      return const SyncReport(
        outcome: SyncOutcome.failedFallback,
        message: 'Offline — using locally cached universe packs.',
      );
    }
  }

  Future<PackManifest> _mergeWithBundledManifest(PackManifest remote) async {
    final bundled = await repository.loadManifest();
    final packsById = <String, PackManifestEntry>{
      for (final p in bundled.packs) p.id: p,
    };
    for (final p in remote.packs) {
      packsById[p.id] = p;
    }
    final eventsById = {for (final e in bundled.events) e.id: e};
    for (final e in remote.events) {
      eventsById[e.id] = e;
    }
    return bundled.copyWith(
      manifestVersion: remote.manifestVersion,
      packs: List<PackManifestEntry>.unmodifiable(packsById.values),
      events: List.unmodifiable(eventsById.values),
    );
  }

  /// Resolves a list of active delta pack IDs (bundled or locally cached remote
  /// packs) and applies them cleanly onto the active base pack.
  Future<UniversePack?> applyActiveDeltaPackIds(Set<String> packIds) async {
    if (repository.activePack == null) return null;
    if (packIds.isEmpty) {
      return repository.applyDeltaPacks(const []);
    }
    final manifest = await repository.loadManifest();
    final deltas = <UniversePack>[];
    for (final id in packIds) {
      final cached = await cacheStore.readCachedPack(id);
      if (cached != null) {
        deltas.add(cached.pack);
        continue;
      }
      final entry = manifest.entryById(id);
      if (entry != null && entry.assetPath.isNotEmpty) {
        final loaded = await _loadBundledPackWithoutActivating(entry);
        if (loaded != null) deltas.add(loaded);
      }
    }
    return repository.applyDeltaPacks(deltas);
  }

  Future<UniversePack?> _loadBundledPackWithoutActivating(
    PackManifestEntry entry,
  ) async {
    final previousBase = repository.activePack;
    if (previousBase == null) return null;
    // Load via repository cache, then immediately restore base pack before merging.
    final deltaPack = await repository.loadPack(entry.assetPath);
    repository.registerCachedPack(entry.id, deltaPack);
    await repository.loadPackById(previousBase.id);
    return deltaPack;
  }
}
