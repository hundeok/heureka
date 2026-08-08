import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:heureka/core/errors/app_failure.dart';
import 'package:heureka/features/universe/data/repositories/universe_repository_impl.dart';
import 'package:heureka/features/universe/domain/entities/atom_edge.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('UniverseRepositoryImpl', () {
    late UniverseRepositoryImpl repository;

    setUp(() {
      repository = UniverseRepositoryImpl();
    });

    test('loadPack loads JSON correctly and caches it', () async {
      final pack1 = await repository.loadPack(
        'assets/data/universe_pack_v1.json',
      );
      expect(pack1.atoms.isNotEmpty, isTrue);
      expect(pack1.edges.isNotEmpty, isTrue);
      expect(pack1.discoveries.isNotEmpty, isTrue);

      // Verify directionality was parsed
      final hasBidirectional = pack1.edges.any(
        (e) => e.directionality == EdgeDirectionality.bidirectional,
      );
      final hasDirected = pack1.edges.any(
        (e) => e.directionality == EdgeDirectionality.directed,
      );
      expect(
        hasBidirectional,
        isTrue,
        reason: 'Should have bidirectional edges',
      );
      expect(hasDirected, isTrue, reason: 'Should have directed edges');

      // Test caching
      final pack2 = await repository.loadPack(
        'assets/data/universe_pack_v1.json',
      );
      expect(identical(pack1, pack2), isTrue);
    });

    test('findDiscovery returns correct discovery or null', () async {
      await repository.loadPack('assets/data/universe_pack_v1.json');

      final discovery = repository.findDiscovery(
        'ambient_computing',
        'bioluminescence',
      );
      expect(discovery, isNotNull);
      expect(discovery!.title, 'Organic Displays');

      // Order should not matter
      final discoveryReverse = repository.findDiscovery(
        'bioluminescence',
        'ambient_computing',
      );
      expect(discoveryReverse, isNotNull);
      expect(identical(discovery, discoveryReverse), isTrue);

      final noDiscovery = repository.findDiscovery(
        'ambient_computing',
        'ancient_maps',
      );
      expect(noDiscovery, isNull);
    });

    test('weighted traversal honors directionality', () async {
      await repository.loadPack('assets/data/universe_pack_v1.json');

      final neighbors = repository.strongestNeighbors('loneliness', limit: 2);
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
      'runtime loading rejects malformed pack data with AppFailure',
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
      },
    );
  });
}
