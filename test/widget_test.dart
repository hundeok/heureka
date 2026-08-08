import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heureka/core/database/app_database.dart';
import 'package:heureka/core/providers/database_provider.dart';
import 'package:heureka/features/universe/presentation/providers/universe_provider.dart';
import 'package:heureka/features/universe/presentation/widgets/universe_canvas.dart';
import 'package:heureka/main.dart';

void main() {
  testWidgets('real graph → Discovery → save → Constellation vertical slice', (
    tester,
  ) async {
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
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byType(UniverseCanvas), findsOneWidget);

    final canvasContext = tester.element(find.byType(UniverseCanvas));
    final container = ProviderScope.containerOf(canvasContext);
    final repository = container.read(universeRepositoryProvider);
    final initialState = container.read(universeSessionProvider);
    expect(initialState.visibleAtomIds, hasLength(12));

    final pack = await repository.loadPack('assets/data/universe_pack_v1.json');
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
    final paintFinder = find.descendant(
      of: find.byType(UniverseCanvas),
      matching: find.byType(CustomPaint),
    );
    final canvasSize = tester.getSize(paintFinder);
    final progress = sqrt((expandableIndex + 0.5) / 12);
    final theta = expandableIndex * 2.39996;
    final localPosition = Offset(
      (canvasSize.width / 2 + progress * canvasSize.width * 0.39 * cos(theta))
          .clamp(60, canvasSize.width - 60),
      (canvasSize.height / 2 + progress * canvasSize.height * 0.36 * sin(theta))
          .clamp(60, canvasSize.height - 60),
    );

    await tester.tapAt(tester.getTopLeft(paintFinder) + localPosition);
    await tester.pump(const Duration(milliseconds: 20));
    final expandedState = container.read(universeSessionProvider);
    expect(expandedState.selectedAtomId, selectedAtom.id);
    expect(
      expandedState.visibleAtomIds.length,
      greaterThan(initialState.visibleAtomIds.length),
    );

    container
        .read(universeSessionProvider.notifier)
        .resolveCollision('ambient_computing', 'bioluminescence');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Organic Displays'), findsOneWidget);
    expect(
      find.text('Living interfaces that glow based on data.'),
      findsOneWidget,
    );

    expect(find.byKey(const Key('discovery-title')), findsOneWidget);
    expect(find.byKey(const Key('discovery-pitch')), findsOneWidget);
    expect(find.byKey(const Key('discovery-why')), findsOneWidget);
    final saveButton = find.byKey(const Key('save-discovery'));
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(container.read(universeSessionProvider).currentDiscovery, isNull);
    await tester.pump(const Duration(seconds: 5));

    await tester.tap(find.byKey(const Key('constellation-control')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('CONSTELLATION'), findsOneWidget);
    expect(find.text('Organic Displays'), findsOneWidget);
  });
}
