import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heureka/features/universe/presentation/providers/universe_provider.dart';
import 'package:heureka/features/universe/domain/entities/discovery.dart';

void main() {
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
      expect(container.read(universeSessionProvider).visibleAtomIds, {'a1', 'a2'});

      notifier.addVisibleAtoms({'a2', 'a3'});
      expect(container.read(universeSessionProvider).visibleAtomIds, {'a1', 'a2', 'a3'});
    });

    test('removeVisibleAtom removes specific id', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(universeSessionProvider.notifier);
      notifier.addVisibleAtoms({'a1', 'a2', 'a3'});
      
      notifier.removeVisibleAtom('a2');
      expect(container.read(universeSessionProvider).visibleAtomIds, {'a1', 'a3'});
    });

    test('discovery state management', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(universeSessionProvider.notifier);
      
      final disc = Discovery(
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
  });
}
