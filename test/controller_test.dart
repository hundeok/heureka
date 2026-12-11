import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heureka/features/universe/data/repositories/universe_repository_impl.dart';
import 'package:heureka/features/universe/domain/entities/discovery.dart';
import 'package:heureka/features/universe/domain/entities/discovery_lineage.dart';
import 'package:heureka/features/universe/domain/services/taste_profile_tracker.dart';
import 'package:heureka/features/universe/presentation/providers/universe_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('UniverseSessionController', () {
    test('initial state is correct', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(universeSessionProvider);
      expect(state.visibleAtomIds.isEmpty, isTrue);
      expect(state.currentDiscovery, isNull);
    });

    test('addVisibleAtoms adds unique ids', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(universeSessionProvider.notifier);

      notifier.addVisibleAtoms({'a1', 'a2'});
      expect(container.read(universeSessionProvider).visibleAtomIds, {
        'a1',
        'a2',
      });

      notifier.addVisibleAtoms({'a2', 'a3'});
      expect(container.read(universeSessionProvider).visibleAtomIds, {
        'a1',
        'a2',
        'a3',
      });
    });

    test('removeVisibleAtom removes specific id', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(universeSessionProvider.notifier);
      notifier.addVisibleAtoms({'a1', 'a2', 'a3'});

      notifier.removeVisibleAtom('a2');
      expect(container.read(universeSessionProvider).visibleAtomIds, {
        'a1',
        'a3',
      });
    });

    test('discovery state management', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(universeSessionProvider.notifier);

      const disc = Discovery(
        id: 'd1',
        atomIds: ['a1', 'a2'],
        title: 'Title',
        pitch: 'Pitch',
        whyItWorks: 'Why',
        tags: [],
        possibleForms: [],
        noveltyScore: 0.5,
        feasibilityScore: 0.5,
      );

      notifier.setCurrentDiscovery(disc);
      expect(container.read(universeSessionProvider).currentDiscovery, disc);

      notifier.clearDiscovery();
      expect(container.read(universeSessionProvider).currentDiscovery, isNull);
    });

    test(
      'tap expansion selects atom and adds only weighted neighbors',
      () async {
        final repository = UniverseRepositoryImpl();
        await repository.loadPack('assets/data/universe_pack_v1.json');
        final container = ProviderContainer(
          overrides: [universeRepositoryProvider.overrideWithValue(repository)],
        );
        addTearDown(container.dispose);
        final notifier = container.read(universeSessionProvider.notifier);
        notifier.setVisibleAtoms({'loneliness'});

        final added = notifier.expandFrom('loneliness');
        final state = container.read(universeSessionProvider);

        expect(state.selectedAtomId, 'loneliness');
        expect(added, {'belonging', 'digital_nomadism'});
        expect(state.visibleAtomIds, {
          'loneliness',
          'belonging',
          'digital_nomadism',
        });
      },
    );

    test(
      'collision resolves repository Discovery into logical state',
      () async {
        final repository = UniverseRepositoryImpl();
        await repository.loadPack('assets/data/universe_pack_v1.json');
        final container = ProviderContainer(
          overrides: [universeRepositoryProvider.overrideWithValue(repository)],
        );
        addTearDown(container.dispose);

        final discovery = container
            .read(universeSessionProvider.notifier)
            .resolveCollision('ambient_computing', 'bioluminescence');

        expect(discovery?.title, 'Organic Displays');
        expect(
          container.read(universeSessionProvider).currentDiscovery,
          discovery,
        );
      },
    );

    test(
      'Living Sliding Window evicts oldest unprotected clouds while preserving kept and selected atoms',
      () async {
        final repository = UniverseRepositoryImpl();
        final pack = await repository.loadDefaultPack();
        final container = ProviderContainer(
          overrides: [universeRepositoryProvider.overrideWithValue(repository)],
        );
        addTearDown(container.dispose);
        final notifier = container.read(universeSessionProvider.notifier);

        notifier.setWindowCapacity(12);
        final initial = pack.atoms.take(12).map((a) => a.id).toSet();
        final oldestId = initial.first;
        final keptId = initial.elementAt(1);
        notifier.setVisibleAtoms(initial);
        notifier.setKeptAtoms({keptId});

        // Expanding adds 2 new clouds, forcing eviction of 2 oldest unprotected atoms.
        notifier.expandFrom(pack.atoms.first.id);
        final next = container.read(universeSessionProvider);

        expect(next.visibleAtomIds.length, lessThanOrEqualTo(12));
        expect(next.visibleAtomIds, contains(oldestId)); // selected
        expect(next.visibleAtomIds, contains(keptId)); // kept in orbit
      },
    );

    test(
      'sendDiscoveryToSky enables recursive Generation 2 collisions and two-discovery fusion',
      () async {
        final repository = UniverseRepositoryImpl();
        await repository.loadDefaultPack();
        final container = ProviderContainer(
          overrides: [universeRepositoryProvider.overrideWithValue(repository)],
        );
        addTearDown(container.dispose);
        final notifier = container.read(universeSessionProvider.notifier);

        final gen1 = notifier.resolveCollision(
          'ambient_computing',
          'bioluminescence',
        )!;
        final cloudId1 = notifier.sendDiscoveryToSky(gen1);
        expect(
          container.read(universeSessionProvider).visibleAtomIds,
          contains(cloudId1),
        );
        expect(
          container.read(universeSessionProvider).currentDiscovery,
          isNull,
        );

        final gen2 = notifier.resolveCollision(cloudId1, 'deep_sea_ecology');
        expect(gen2, isNotNull);
        expect(gen2!.originType, DiscoveryOriginType.mutated);
        expect(gen2.lineage?.generation, 2);
        expect(gen2.lineage?.parentDiscoveryId, gen1.id);
        expect(
          gen2.atomIds,
          containsAll([
            'ambient_computing',
            'bioluminescence',
            'deep_sea_ecology',
          ]),
        );

        final otherGen1 = notifier.resolveCollision(
          'sleep_debt',
          'territory_capture',
        )!;
        final cloudId2 = notifier.sendDiscoveryToSky(otherGen1);
        final fused = notifier.resolveCollision(cloudId1, cloudId2);
        expect(fused, isNotNull);
        expect(fused!.lineage?.generation, 2);
        expect(fused.atomIds.length, greaterThanOrEqualTo(4));
      },
    );

    test(
      'UserTasteTracker balances familiar, adjacent, and Black Swan atoms once signals exist',
      () async {
        final repository = UniverseRepositoryImpl();
        final pack = await repository.loadDefaultPack();
        final tracker = UserTasteTracker();

        final coldA = tracker.selectBalanced(pack.atoms, count: 12, seed: 42);
        final coldB = tracker.selectBalanced(pack.atoms, count: 12, seed: 42);
        expect(coldA, equals(coldB));

        final techAtom = repository.atomById('ambient_computing')!;
        final flickedAtom = repository.atomById('status_signaling')!;
        tracker.recordSaveOrMutate([techAtom]);
        tracker.recordTap(techAtom);
        tracker.recordFlick(flickedAtom);

        final warmed = tracker.selectBalanced(pack.atoms, count: 12, seed: 42);
        expect(warmed, hasLength(12));
        expect(warmed.map((a) => a.id), contains('ambient_computing'));
        expect(
          warmed.map((a) => a.category).toSet().length,
          greaterThanOrEqualTo(3),
          reason: '60/25/15 selection must preserve cross-category diversity.',
        );
      },
    );
  });
}
