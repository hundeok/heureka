import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heureka/core/config/live_universe_config.dart';
import 'package:heureka/core/database/app_database.dart';
import 'package:heureka/core/providers/database_provider.dart';
import 'package:heureka/features/universe/data/datasources/remote_deep_branch_expander.dart';
import 'package:heureka/features/universe/data/datasources/remote_pack_sync_datasource.dart';
import 'package:heureka/features/universe/data/repositories/local_pack_cache_store.dart';
import 'package:heureka/features/universe/data/repositories/universe_repository_impl.dart';
import 'package:heureka/features/universe/data/repositories/universe_sync_service.dart';
import 'package:heureka/features/universe/domain/entities/atom_edge.dart';
import 'package:heureka/features/universe/domain/entities/idea_atom.dart';
import 'package:heureka/features/universe/domain/repositories/deep_branch_expander.dart';
import 'package:heureka/features/universe/domain/services/universe_pack_merger.dart';
import 'package:heureka/features/universe/presentation/providers/universe_provider.dart';

class _MockAdapter implements HttpClientAdapter {
  _MockAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(
  int statusCode,
  String body, {
  Map<String, List<String>>? headers,
}) {
  return ResponseBody.fromString(
    body,
    statusCode,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
      ...?headers,
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('UniversePackMerger & Deep Branching', () {
    test(
      'merges Museum Night event delta onto Core v2 without duplicates or dangling edges',
      () async {
        final repo = UniverseRepositoryImpl();
        final core = await repo.loadDefaultPack();
        final museumRaw = await File(
          'assets/data/pack_event_museum_night.json',
        ).readAsString();
        final museum = repo.packParser.parse(json.decode(museumRaw));

        final merged = const UniversePackMerger().merge(
          base: core,
          deltas: [museum],
        );

        final expectedUniqueAtomCount = {
          ...core.atoms.map((a) => a.id),
          ...museum.atoms.map((a) => a.id),
        }.length;
        expect(merged.atoms.length, expectedUniqueAtomCount);
        expect(
          merged.atoms.map((a) => a.id).toSet().length,
          merged.atoms.length,
        );
        expect(
          merged.discoveries.length,
          core.discoveries.length + museum.discoveries.length,
        );

        final atomIds = merged.atoms.map((a) => a.id).toSet();
        for (final edge in merged.edges) {
          expect(atomIds.contains(edge.sourceAtomId), isTrue);
          expect(atomIds.contains(edge.targetAtomId), isTrue);
        }

        // Apply live onto repository and confirm Museum Night curated + Tier-2 cross-pack sparks work.
        repo.applyDeltaPacks([museum]);
        expect(repo.activeDeltaPackIds, {'pack_event_museum_night'});
        expect(repo.atomById('kintsugi_vault'), isNotNull);
        expect(
          repo.findExactDiscovery('kintsugi_vault', 'patina_clock')?.title,
          'Scarline Chronicle',
        );
        // Cross-pack Tier-2 collision between a Core v2 atom and a Museum Night atom
        final crossSpark = repo.findDiscovery('loneliness', 'kintsugi_vault');
        expect(crossSpark, isNotNull);
      },
    );

    test(
      'twoHopNeighbors prevents dead-ends when all direct neighbors are already visible',
      () async {
        final repo = UniverseRepositoryImpl();
        await repo.loadDefaultPack();
        final direct = repo.strongestNeighbors('loneliness', limit: 100);
        final exclude = {'loneliness', ...direct.map((a) => a.id)};

        final twoHop = repo.twoHopNeighbors(
          'loneliness',
          excludeIds: exclude,
          limit: 3,
        );
        expect(twoHop, hasLength(3));
        expect(twoHop.every((a) => !exclude.contains(a.id)), isTrue);
      },
    );
  });

  group('UniverseSyncService & Drift v4 LocalPackCacheStore', () {
    late AppDatabase db;
    late LocalPackCacheStore cacheStore;
    late UniverseRepositoryImpl repo;
    late String museumPackJson;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      cacheStore = LocalPackCacheStore(db);
      repo = UniverseRepositoryImpl();
      museumPackJson = await File(
        'assets/data/pack_event_museum_night.json',
      ).readAsString();
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'syncNow downloads remote manifest + delta pack on 200, short-circuits on 304, and hydrates cold restarts offline',
      () async {
        const config = LiveUniverseConfig(
          apiBaseUrl: 'https://live.heureka.test',
          apiAnonKey: 'test-anon-key',
        );

        final remoteManifestJson = json.encode({
          'manifestVersion': 2,
          'defaultPackId': 'pack_core_v2',
          'packs': [
            {
              'id': 'pack_core_v2',
              'name': 'Core Living Universe',
              'description': 'Base core pack.',
              'version': '2.0.0',
              'schemaVersion': 2,
              'kind': 'core',
              'assetPath': 'assets/data/universe_pack_v2.json',
            },
            {
              'id': 'pack_event_museum_night',
              'name': 'Museum Night',
              'description': 'Remote synced world event.',
              'version': '1.0.0',
              'schemaVersion': 2,
              'kind': 'event',
              'remoteUrl': 'https://live.heureka.test/packs/museum_night.json',
              'etag': '"museum-v1"',
              'targetBasePackId': 'pack_core_v2',
            },
          ],
          'events': [
            {
              'id': 'event_museum_night',
              'title': 'Museum Night',
              'subtitle': 'Remote twilight gallery artifacts.',
              'packId': 'pack_event_museum_night',
              'kind': 'museumNight',
            },
          ],
        });

        final adapter = _MockAdapter((options) async {
          if (options.uri.toString() == config.manifestUrl) {
            if (options.headers['If-None-Match'] == '"manifest-v1"') {
              return _jsonResponse(304, '');
            }
            return _jsonResponse(
              200,
              remoteManifestJson,
              headers: {
                'etag': ['"manifest-v1"'],
              },
            );
          }
          if (options.uri.toString() ==
              'https://live.heureka.test/packs/museum_night.json') {
            return _jsonResponse(
              200,
              museumPackJson,
              headers: {
                'etag': ['"museum-v1"'],
              },
            );
          }
          return _jsonResponse(404, '{}');
        });

        final dio = Dio(
          BaseOptions(
            validateStatus: (status) =>
                status != null && (status == 200 || status == 304),
          ),
        )..httpClientAdapter = adapter;

        final remoteDataSource = RemotePackSyncDataSource(
          config: config,
          dio: dio,
        );
        final syncService = UniverseSyncService(
          repository: repo,
          cacheStore: cacheStore,
          remoteDataSource: remoteDataSource,
        );

        // First sync: 200 OK downloads manifest + remote pack into Drift v4
        final first = await syncService.syncNow();
        expect(first.outcome, SyncOutcome.synced);
        expect(first.downloadedPackIds, ['pack_event_museum_night']);
        expect(
          adapter.requests.first.headers['Authorization'],
          'Bearer test-anon-key',
        );

        // Second sync: sends If-None-Match and receives 304 Not Modified
        final second = await syncService.syncNow();
        expect(second.outcome, SyncOutcome.upToDate);
        expect(adapter.requests.last.headers['If-None-Match'], '"manifest-v1"');

        // Cold restart simulation: fresh repository hydrates entirely from Drift v4 offline
        final freshRepo = UniverseRepositoryImpl();
        final freshSync = UniverseSyncService(
          repository: freshRepo,
          cacheStore: cacheStore,
          remoteDataSource: remoteDataSource,
        );
        final hydratedCount = await freshSync.hydrateLocalCache();
        expect(hydratedCount, 1);

        final loadedFromCache = await freshRepo.loadPackById(
          'pack_event_museum_night',
        );
        expect(loadedFromCache.atoms, hasLength(12));
      },
    );

    test(
      'corrupt remote payload fails safely without poisoning existing Drift cache',
      () async {
        const config = LiveUniverseConfig(
          apiBaseUrl: 'https://live.heureka.test',
        );
        final adapter = _MockAdapter(
          (_) async => _jsonResponse(200, '{"broken": true}'),
        );
        final dio = Dio(BaseOptions(validateStatus: (status) => status == 200))
          ..httpClientAdapter = adapter;

        final service = UniverseSyncService(
          repository: repo,
          cacheStore: cacheStore,
          remoteDataSource: RemotePackSyncDataSource(config: config, dio: dio),
        );

        final report = await service.syncNow();
        expect(report.outcome, SyncOutcome.failedFallback);
        expect(await cacheStore.readAllCachedPacks(), isEmpty);
      },
    );

    test('offline unconfigured mode makes zero network requests', () async {
      const config = LiveUniverseConfig();
      final adapter = _MockAdapter(
        (_) async => throw StateError('Should never make network call'),
      );
      final dio = Dio()..httpClientAdapter = adapter;
      final service = UniverseSyncService(
        repository: repo,
        cacheStore: cacheStore,
        remoteDataSource: RemotePackSyncDataSource(config: config, dio: dio),
      );

      final report = await service.syncNow();
      expect(report.outcome, SyncOutcome.offlineUnconfigured);
      expect(adapter.requests, isEmpty);
    });

    test(
      'LiveUniverseConfig routes Supabase Edge Function URLs and headers cleanly',
      () {
        const cfg = LiveUniverseConfig(
          supabaseUrl: 'https://heureka-ref.supabase.co/',
          supabasePublishableKey: 'sb_publishable_demo',
        );
        expect(cfg.isRemoteConfigured, isTrue);
        expect(cfg.isSupabaseConfigured, isTrue);
        expect(
          cfg.manifestUrl,
          'https://heureka-ref.supabase.co/functions/v1/v1-manifest',
        );
        expect(
          cfg.expandUrl,
          'https://heureka-ref.supabase.co/functions/v1/v1-expand',
        );
        expect(cfg.defaultHeaders['apikey'], 'sb_publishable_demo');
        expect(
          cfg.defaultHeaders['Authorization'],
          'Bearer sb_publishable_demo',
        );
      },
    );
  });

  group('RemoteDeepBranchExpander & Session Hook', () {
    test(
      'POST /v1/expand parses validated remote branch and registers live into session',
      () async {
        const config = LiveUniverseConfig(
          apiBaseUrl: 'https://live.heureka.test',
        );
        final adapter = _MockAdapter((options) async {
          expect(options.uri.toString(), config.expandUrl);
          return _jsonResponse(
            200,
            json.encode({
              'atoms': [
                {
                  'id': 'remote_tidal_clock',
                  'label': 'Tidal Clock',
                  'category': 'mechanism',
                  'rarity': 'rare',
                  'summary': 'A gentle timekeeper synced to coastal tides.',
                  'sourceName': 'Oceanography',
                  'sourceUrl': '',
                  'tags': ['time', 'ocean'],
                  'relatedAtomIds': ['loneliness'],
                  'novelty': 0.81,
                },
              ],
              'edges': [
                {
                  'id': 'edge_remote_1',
                  'sourceAtomId': 'loneliness',
                  'targetAtomId': 'remote_tidal_clock',
                  'type': 'enables',
                  'weight': 0.88,
                  'directionality': 'bidirectional',
                },
              ],
              'discoveries': <Object?>[],
            }),
          );
        });
        final dio = Dio()..httpClientAdapter = adapter;
        final expander = RemoteDeepBranchExpander(config: config, dio: dio);

        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final container = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(db),
            liveUniverseConfigProvider.overrideWithValue(config),
            deepBranchExpanderProvider.overrideWithValue(expander),
          ],
        );
        addTearDown(container.dispose);

        final repo = container.read(universeRepositoryProvider);
        await repo.loadDefaultPack();
        final source = repo.atomById('loneliness')!;

        // Exhaust all direct + 2-hop neighbors so remote deep-branch expansion fires.
        final allLocalIds = repo.activePack!.atoms.map((a) => a.id).toSet();
        container
            .read(universeSessionProvider.notifier)
            .setVisibleAtoms(allLocalIds);
        container.read(universeSessionProvider.notifier).expandFrom(source.id);

        await Future<void>.delayed(const Duration(milliseconds: 40));

        expect(repo.atomById('remote_tidal_clock'), isNotNull);
        expect(
          container.read(universeSessionProvider).visibleAtomIds,
          contains('remote_tidal_clock'),
        );
        expect(
          repo.edgeBetween('loneliness', 'remote_tidal_clock')?.type,
          AtomRelationType.enables,
        );
      },
    );

    test(
      'degrades silently to empty result when offline or server errors',
      () async {
        const config = LiveUniverseConfig(
          apiBaseUrl: 'https://live.heureka.test',
        );
        final adapter = _MockAdapter((_) async => _jsonResponse(503, 'down'));
        final dio = Dio()..httpClientAdapter = adapter;
        final expander = RemoteDeepBranchExpander(config: config, dio: dio);

        const atom = IdeaAtom(
          id: 'loneliness',
          label: 'Loneliness',
          category: IdeaCategory.emotion,
          rarity: AtomRarity.common,
          summary: 'Quiet ache.',
          sourceName: 'Psychology',
          tags: ['emotion'],
          relatedAtomIds: [],
          novelty: 0.25,
        );

        final result = await expander.expandBranch(
          sourceAtom: atom,
          visibleAtomIds: {'loneliness'},
          knownAtomIds: {'loneliness'},
          tasteWeights: const {},
        );
        expect(result, BranchExpansionResult.empty);
      },
    );
  });
}
