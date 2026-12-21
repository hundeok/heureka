import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heureka/core/database/app_database.dart';
import 'package:heureka/core/providers/database_provider.dart';
import 'package:heureka/features/universe/presentation/providers/universe_provider.dart';
import 'package:heureka/features/universe/presentation/simulation/spatial_grid.dart';
import 'package:heureka/features/universe/presentation/widgets/universe_canvas.dart';
import 'package:heureka/main.dart';

void main() {
  setUp(rootBundle.clear);

  testWidgets(
    'real graph → Discovery → Mutate → save → Constellation detail & delete vertical slice',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 1200);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(database)],
          child: const HeurekaApp(),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final canvasContext = tester.element(find.byType(UniverseCanvas));
      final container = ProviderScope.containerOf(canvasContext);
      for (var attempt = 0; attempt < 10; attempt++) {
        if (container.read(universeSessionProvider).visibleAtomIds.length ==
            12) {
          break;
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump();
      }
      expect(find.byType(UniverseCanvas), findsOneWidget);

      final repository = container.read(universeRepositoryProvider);
      final initialState = container.read(universeSessionProvider);
      expect(initialState.visibleAtomIds, hasLength(12));

      final pack = await repository.loadDefaultPack();
      final initialAtoms = (pack.atoms.toList()..shuffle(Random(42)))
          .take(12)
          .toList();
      var expandableIndex = -1;
      for (var index = 0; index < initialAtoms.length; index++) {
        final atomId = initialAtoms[index].id;
        final hasHiddenNeighbor = repository
            .strongestNeighbors(atomId, limit: 100)
            .any((atom) => !initialState.visibleAtomIds.contains(atom.id));
        if (hasHiddenNeighbor) {
          expandableIndex = index;
          break;
        }
      }
      expect(expandableIndex, greaterThanOrEqualTo(0));
      final selectedAtom = initialAtoms[expandableIndex];
      final paintFinder = find
          .descendant(
            of: find.byType(UniverseCanvas),
            matching: find.byType(CustomPaint),
          )
          .last;
      final placements = SpatialLayout.poissonLike(
        viewport: tester.getSize(paintFinder),
        count: 12,
        seed: 42,
        sideMargin: 72,
        topMargin: 150,
        bottomMargin: 120,
      );
      await tester.tapAt(
        tester.getTopLeft(paintFinder) + placements[expandableIndex],
      );
      await tester.pump(const Duration(milliseconds: 20));
      final expandedState = container.read(universeSessionProvider);
      expect(expandedState.selectedAtomId, selectedAtom.id);
      expect(
        expandedState.visibleAtomIds.length,
        greaterThan(initialState.visibleAtomIds.length),
      );

      // Trigger curated Tier-1 discovery, verify tap-above-modal dismiss works,
      // then re-open for Mutate -> Save vertical slice.
      container
          .read(universeSessionProvider.notifier)
          .resolveCollision('ambient_computing', 'bioluminescence');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Organic Displays'), findsOneWidget);

      // Tap empty dimmed barrier space above the modal sheet to dismiss
      await tester.tapAt(const Offset(400, 40));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Organic Displays'), findsNothing);
      expect(container.read(universeSessionProvider).currentDiscovery, isNull);

      // Re-open curated Tier-1 discovery
      container
          .read(universeSessionProvider.notifier)
          .resolveCollision('ambient_computing', 'bioluminescence');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Organic Displays'), findsOneWidget);
      expect(find.byKey(const Key('send-to-sky')), findsOneWidget);

      // Mutate in-sheet (Gen 1 -> Gen 2: Desk Tide Vial)
      final mutateChip = find.byKey(const Key('mutate-chip-smaller'));
      await tester.ensureVisible(mutateChip);
      await tester.tap(mutateChip);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Desk Tide Vial'), findsOneWidget);
      expect(find.byKey(const Key('mutation-back')), findsOneWidget);

      // Save mutated discovery (persists both root & child lineage)
      final saveButton = find.byKey(const Key('save-discovery'));
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(container.read(universeSessionProvider).currentDiscovery, isNull);
      await tester.pump(const Duration(seconds: 5));

      // Navigate to Constellation, verify Star Map renders cleanly, then inspect
      // saved mutation + Idea DNA detail + delete
      await tester.tap(find.byKey(const Key('constellation-control')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('CONSTELLATION'), findsOneWidget);
      expect(find.text('Desk Tide Vial'), findsOneWidget);

      await tester.tap(find.byKey(const Key('tab-star-map')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byKey(const Key('constellation-star-map')), findsOneWidget);

      await tester.tap(find.byKey(const Key('tab-discoveries')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      await tester.tap(find.text('Desk Tide Vial'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('detail-title')), findsOneWidget);
      expect(find.text('IDEA DNA'), findsOneWidget);

      // Open Forge (MAKE IT) from Constellation detail, switch mode, copy spec, and return
      final openForgeBtn = find.byKey(const Key('detail-open-forge'));
      await tester.ensureVisible(openForgeBtn);
      await tester.tap(openForgeBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('FORGE · MAKE IT'), findsOneWidget);
      expect(find.byKey(const Key('forge-title')), findsOneWidget);

      final soloMode = find.byKey(const Key('forge-mode-soloApp'));
      await tester.ensureVisible(soloMode);
      await tester.tap(soloMode);
      await tester.pump();

      final copySpecBtn = find.byKey(const Key('forge-copy-spec'));
      await tester.ensureVisible(copySpecBtn);
      await tester.tap(copySpecBtn);
      await tester.pump();
      expect(find.text('Copied Master Build Spec'), findsOneWidget);

      await tester.tap(find.byTooltip('Back to Constellation'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 300));

      // Re-open detail sheet and delete cleanly
      await tester.tap(find.text('Desk Tide Vial'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byKey(const Key('delete-discovery')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Desk Tide Vial'), findsNothing);
    },
  );

  testWidgets(
    'Settings switches universe pack to Nocturne theme and toggles preferences',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 1200);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(database)],
          child: const HeurekaApp(),
        ),
      );
      final canvasContext = tester.element(find.byType(UniverseCanvas));
      final container = ProviderScope.containerOf(canvasContext);
      for (var attempt = 0; attempt < 10; attempt++) {
        if (container.read(universeSessionProvider).visibleAtomIds.length ==
            12) {
          break;
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump();
      }
      expect(
        container.read(universeSessionProvider).visibleAtomIds,
        hasLength(12),
      );

      await tester.tap(find.byKey(const Key('settings-control')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('SETTINGS'), findsOneWidget);

      for (var attempt = 0; attempt < 10; attempt++) {
        if (find
            .byKey(const Key('pack-option-pack_theme_nocturne'))
            .evaluate()
            .isNotEmpty) {
          break;
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump();
      }

      await tester.tap(
        find.byKey(const Key('pack-option-pack_theme_nocturne')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      for (var attempt = 0; attempt < 12; attempt++) {
        if (container.read(universeRepositoryProvider).activePack?.id ==
            'pack_theme_nocturne') {
          break;
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump();
      }

      expect(
        container.read(universeRepositoryProvider).activePack?.id,
        'pack_theme_nocturne',
      );
      expect(
        container.read(universeSessionProvider).visibleAtomIds,
        hasLength(12),
      );

      // Re-open Settings, toggle Museum Night World Event on, and verify delta
      // pack merges 12 Museum Night atoms onto Nocturne (24 + 12 = 36) and
      // shows the subtle World Event indicator on the Sky.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(const Key('settings-control')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final eventCard = find.byKey(const Key('world-event-event_museum_night'));
      await tester.ensureVisible(eventCard);
      await tester.tap(eventCard);
      await tester.pump();

      final moodChip = find.byKey(const Key('mood-quiet'));
      await tester.ensureVisible(moodChip);
      await tester.tap(moodChip);
      await tester.pump();
      expect(container.read(activeMoodProvider).name, 'quiet');

      await tester.tap(find.byTooltip('Back to the sky'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      for (var attempt = 0; attempt < 15; attempt++) {
        if (container
                .read(universeRepositoryProvider)
                .activePack
                ?.atoms
                .length ==
            36) {
          break;
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump();
      }
      expect(
        container.read(universeRepositoryProvider).activePack?.atoms.length,
        36,
      );
      expect(find.byKey(const Key('world-event-indicator')), findsOneWidget);
      expect(find.text('✦ Museum Night'), findsOneWidget);
    },
  );
}
