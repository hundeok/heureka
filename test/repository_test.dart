import 'package:flutter_test/flutter_test.dart';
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
      final pack1 = await repository.loadPack('assets/data/universe_pack_v1.json');
      expect(pack1.atoms.isNotEmpty, isTrue);
      expect(pack1.edges.isNotEmpty, isTrue);
      expect(pack1.discoveries.isNotEmpty, isTrue);

      // Verify directionality was parsed
      final hasBidirectional = pack1.edges.any((e) => e.directionality == EdgeDirectionality.bidirectional);
      final hasDirected = pack1.edges.any((e) => e.directionality == EdgeDirectionality.directed);
      expect(hasBidirectional, isTrue, reason: 'Should have bidirectional edges');
      expect(hasDirected, isTrue, reason: 'Should have directed edges');

      // Test caching
      final pack2 = await repository.loadPack('assets/data/universe_pack_v1.json');
      expect(identical(pack1, pack2), isTrue);
    });

    test('findDiscovery returns correct discovery or null', () async {
      await repository.loadPack('assets/data/universe_pack_v1.json');
      
      final discovery = repository.findDiscovery('ambient_computing', 'bioluminescence');
      expect(discovery, isNotNull);
      expect(discovery!.title, 'Organic Displays');

      // Order should not matter
      final discoveryReverse = repository.findDiscovery('bioluminescence', 'ambient_computing');
      expect(discoveryReverse, isNotNull);
      expect(identical(discovery, discoveryReverse), isTrue);

      final noDiscovery = repository.findDiscovery('ambient_computing', 'ancient_maps');
      expect(noDiscovery, isNull);
    });
  });
}
