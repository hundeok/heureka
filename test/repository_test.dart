import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:heureka/core/errors/app_failure.dart';
import 'package:heureka/features/universe/data/repositories/universe_repository_impl.dart';
import 'package:heureka/features/universe/domain/entities/atom_edge.dart';
import 'package:heureka/features/universe/domain/entities/discovery_lineage.dart';
import 'package:heureka/features/universe/domain/entities/pack_manifest.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('UniverseRepositoryImpl', () {
    late UniverseRepositoryImpl repository;

    setUp(() {
      repository = UniverseRepositoryImpl();
    });

    test(
      'loadManifest parses 4-pack + World Event bundled manifest and caches it',
      () async {
        final manifest1 = await repository.loadManifest();
        expect(manifest1.manifestVersion, 2);
        expect(manifest1.defaultPackId, 'pack_core_v2');
        expect(manifest1.packs, hasLength(4));
        expect(manifest1.defaultEntry.schemaVersion, 2);
        expect(manifest1.defaultEntry.kind, PackKind.core);
        expect(
          manifest1.entryById('pack_theme_nocturne')?.kind,
          PackKind.theme,
        );
        expect(
          manifest1.entryById('pack_event_museum_night')?.kind,
          PackKind.event,
        );
        expect(manifest1.events, hasLength(1));
        expect(
          manifest1.eventById('event_museum_night')?.title,
          'Museum Night',
        );

        final manifest2 = await repository.loadManifest();
        expect(identical(manifest1, manifest2), isTrue);
      },
    );

    test(
      'loadDefaultPack and loadPackById load core v2 and Nocturne theme pack cleanly',
      () async {
        final core = await repository.loadDefaultPack();
        expect(core.id, 'pack_core_v2');
        expect(core.schemaVersion, 2);
        expect(core.atoms.length, 80);
        expect(core.edges.length, greaterThanOrEqualTo(200));
        expect(core.discoveries.length, 50);
        expect(
          core.discoveries.every(
            (d) =>
                d.originType == DiscoveryOriginType.curated &&
                d.lineage?.sourcePackId == 'pack_core_v2' &&
                d.mutations.length == 3,
          ),
          isTrue,
        );

        final nocturne = await repository.loadPackById('pack_theme_nocturne');
        expect(nocturne.id, 'pack_theme_nocturne');
        expect(nocturne.kind, PackKind.theme);
        expect(nocturne.atoms.length, 24);
        expect(nocturne.discoveries.length, 16);
        expect(repository.activePack, same(nocturne));
        expect(repository.atomById('night_clarity'), isNotNull);
        expect(repository.atomById('pheromone_trails'), isNull);

        await expectLater(
          repository.loadPackById('nonexistent_pack'),
          throwsA(
            isA<AppFailure>().having(
              (failure) => failure.code,
              'code',
              AppFailureCode.invalidPack,
            ),
          ),
        );
      },
    );

    test('concurrent loadPack calls deduplicate in-flight I/O', () async {
      var loadCalls = 0;
      final rawPack = await File(
        'assets/data/pack_theme_nocturne.json',
      ).readAsString();
      final completer = Completer<String>();
      final dedupRepo = UniverseRepositoryImpl(
        loadString: (_) {
          loadCalls++;
          return completer.future;
        },
      );

      final futures = List.generate(
        5,
        (_) => dedupRepo.loadPack('assets/data/pack_theme_nocturne.json'),
      );
      completer.complete(rawPack);
      final results = await Future.wait(futures);

      expect(loadCalls, 1);
      for (final pack in results) {
        expect(identical(pack, results.first), isTrue);
      }

      dedupRepo.clearCache();
      expect(dedupRepo.activePack, isNull);
    });

    test(
      'loadPack supports legacy v1 JSON and switches packs cleanly',
      () async {
        final packV1 = await repository.loadPack(
          'assets/data/universe_pack_v1.json',
        );
        expect(packV1.schemaVersion, 1);
        expect(packV1.atoms.length, 36);
        expect(
          packV1.edges.any(
            (e) => e.directionality == EdgeDirectionality.bidirectional,
          ),
          isTrue,
        );
        expect(
          packV1.edges.any(
            (e) => e.directionality == EdgeDirectionality.directed,
          ),
          isTrue,
        );

        final packV1Cached = await repository.loadPack(
          'assets/data/universe_pack_v1.json',
        );
        expect(identical(packV1, packV1Cached), isTrue);

        final packV2 = await repository.loadPack(
          'assets/data/universe_pack_v2.json',
        );
        expect(packV2.atoms.length, 80);
        expect(repository.activePack, same(packV2));
        expect(repository.atomById('pheromone_trails'), isNotNull);

        final restoredV1 = await repository.loadPack(
          'assets/data/universe_pack_v1.json',
        );
        expect(identical(packV1, restoredV1), isTrue);
        expect(repository.atomById('pheromone_trails'), isNull);
      },
    );

    test(
      '2-tier findDiscovery resolves curated Tier 1, grammar Tier 2, and null bounce',
      () async {
        await repository.loadDefaultPack();

        final exact = repository.findDiscovery(
          'ambient_computing',
          'bioluminescence',
        );
        final exactReverse = repository.findDiscovery(
          'bioluminescence',
          'ambient_computing',
        );
        expect(exact, isNotNull);
        expect(exact!.title, 'Organic Displays');
        expect(exact.originType, DiscoveryOriginType.curated);
        expect(identical(exact, exactReverse), isTrue);
        expect(
          repository.findExactDiscovery('ambient_computing', 'bioluminescence'),
          same(exact),
        );

        expect(
          repository.findExactDiscovery('ambient_computing', 'ancient_maps'),
          isNull,
        );
        final synthesized = repository.findDiscovery(
          'ambient_computing',
          'ancient_maps',
        );
        final synthesizedReverse = repository.findDiscovery(
          'ancient_maps',
          'ambient_computing',
        );
        expect(synthesized, isNotNull);
        expect(synthesized!.originType, DiscoveryOriginType.synthesized);
        expect(identical(synthesized, synthesizedReverse), isTrue);
        expect(synthesized.mutations, hasLength(3));

        final bounce = repository.findDiscovery('loneliness', 'sleep_debt');
        expect(bounce, isNull);
      },
    );

    test('weighted traversal honors directionality', () async {
      await repository.loadPack('assets/data/universe_pack_v1.json');

      final neighbors = repository.strongestNeighbors('loneliness');
      expect(neighbors.map((atom) => atom.id), [
        'belonging',
        'digital_nomadism',
      ]);
      expect(
        repository
            .strongestNeighbors('ambient_computing', limit: 100)
            .map((atom) => atom.id),
        isNot(contains('loneliness')),
        reason: 'The loneliness → ambient edge is directed.',
      );
    });

    test(
      'visible relation pairs are resolved from repository indexes',
      () async {
        await repository.loadPack('assets/data/universe_pack_v1.json');

        expect(
          repository.visibleRelationPairs({'loneliness', 'ambient_computing'}),
          {'ambient_computing::loneliness'},
        );
      },
    );

    test(
      'runtime loading rejects malformed pack data and unsupported schema versions',
      () async {
        final source =
            jsonDecode(
                  await File(
                    'assets/data/universe_pack_v1.json',
                  ).readAsString(),
                )
                as Map<String, dynamic>;
        final edges = List<Map<String, dynamic>>.from(
          (source['edges'] as List).map(
            (edge) => Map<String, dynamic>.from(edge as Map),
          ),
        );
        edges.first['weight'] = 2.0;
        source['edges'] = edges;
        final invalidRepository = UniverseRepositoryImpl(
          loadString: (_) async => jsonEncode(source),
        );

        await expectLater(
          invalidRepository.loadPack('ignored'),
          throwsA(
            isA<AppFailure>().having(
              (failure) => failure.code,
              'code',
              AppFailureCode.invalidPack,
            ),
          ),
        );

        final futureSchemaSource =
            jsonDecode(
                  await File(
                    'assets/data/universe_pack_v2.json',
                  ).readAsString(),
                )
                as Map<String, dynamic>;
        futureSchemaSource['schemaVersion'] = 99;
        final unsupportedRepo = UniverseRepositoryImpl(
          loadString: (_) async => jsonEncode(futureSchemaSource),
        );
        await expectLater(
          unsupportedRepo.loadPack('ignored'),
          throwsA(
            isA<AppFailure>().having(
              (failure) => failure.code,
              'code',
              AppFailureCode.invalidPack,
            ),
          ),
        );
      },
    );
  });
}
