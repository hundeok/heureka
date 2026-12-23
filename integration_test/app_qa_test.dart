import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heureka/core/l10n/sky_locale.dart';
import 'package:heureka/core/providers/preferences_provider.dart';
import 'package:heureka/features/universe/presentation/providers/universe_provider.dart';
import 'package:heureka/features/universe/presentation/widgets/universe_canvas.dart';
import 'package:heureka/main.dart';
import 'package:integration_test/integration_test.dart';

Future<void> _waitForSheetSettled(WidgetTester tester, Finder target) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (target.evaluate().isNotEmpty) {
      await tester.ensureVisible(target);
      await tester.pump(const Duration(milliseconds: 100));
      final box = tester.getRect(target);
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      if (box.top >= 0 && box.bottom <= screen.height) {
        return;
      }
    }
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Full live iOS Simulator interactive QA walkthrough', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: HeurekaApp()));

    // 1. Wait for Sky + default pack (pack_core_v2) to boot cleanly
    await tester.pump(const Duration(milliseconds: 400));
    final canvasElement = tester.element(find.byType(UniverseCanvas));
    final container = ProviderScope.containerOf(canvasElement);

    // Ensure clean starting pack (core v2) and deterministic English locale
    await container
        .read(appPreferencesRepositoryProvider)
        .setLocaleCode('en');
    container
        .read(skyLocalePreferenceProvider.notifier)
        .setPreference(SkyLocalePreference.en);
    await container
        .read(appPreferencesRepositoryProvider)
        .setActivePackId(null);
    container.read(activePackIdProvider.notifier).selectPack(null);
    for (var i = 0; i < 20; i++) {
      if (container.read(universeSessionProvider).visibleAtomIds.length == 12) {
        break;
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      container.read(universeSessionProvider).visibleAtomIds,
      hasLength(12),
    );
    expect(
      container.read(universeRepositoryProvider).activePack?.id,
      'pack_core_v2',
    );

    // 2. Repeated tap-expansion stress test (verifies Living Sliding Window cap <= 20)
    final sessionNotifier = container.read(universeSessionProvider.notifier);
    for (var tap = 0; tap < 12; tap++) {
      final visible = container.read(universeSessionProvider).visibleAtomIds;
      final target = visible.elementAt(tap % visible.length);
      sessionNotifier.expandFrom(target);
      await tester.pump(const Duration(milliseconds: 120));
    }
    final afterExpand = container.read(universeSessionProvider);
    expect(afterExpand.visibleAtomIds.length, lessThanOrEqualTo(20));

    // 3. Collision -> DiscoverySheet -> Mutate (Gen 1 -> Gen 2) -> Send to Sky
    sessionNotifier.resolveCollision('ambient_computing', 'bioluminescence');
    final mutateBtn = find.byKey(const Key('mutate-chip-smaller'));
    await _waitForSheetSettled(tester, mutateBtn);
    expect(find.text('Organic Displays'), findsOneWidget);

    await tester.tap(mutateBtn);
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Desk Tide Vial'), findsOneWidget);

    final sendToSkyBtn = find.byKey(const Key('send-to-sky'));
    await _waitForSheetSettled(tester, sendToSkyBtn);
    await tester.tap(sendToSkyBtn);
    await tester.pump(const Duration(milliseconds: 600));

    final synthClouds = container.read(universeSessionProvider).synthesisClouds;
    expect(synthClouds, isNotEmpty);
    final synthCloudId = synthClouds.keys.first;

    // 4. Recursive Gen 3 collision using the live Discovery Cloud -> Save to Constellation
    final evolved = sessionNotifier.resolveCollision(
      synthCloudId,
      'deep_sea_ecology',
    );
    expect(evolved, isNotNull);
    expect(evolved!.lineage?.generation, greaterThanOrEqualTo(3));

    final saveBtn = find.byKey(const Key('save-discovery'));
    await _waitForSheetSettled(tester, saveBtn);
    await tester.tap(saveBtn);
    await tester.pump(const Duration(milliseconds: 600));

    // 5. Constellation -> Inspect Idea DNA detail -> Delete cleanly
    await tester.tap(find.byKey(const Key('constellation-control')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('CONSTELLATION'), findsOneWidget);
    expect(find.text(evolved.title), findsOneWidget);

    await tester.tap(find.text(evolved.title));
    await _waitForSheetSettled(
      tester,
      find.byKey(const Key('delete-discovery')),
    );
    expect(find.text('IDEA DNA'), findsOneWidget);

    // Pass 12: Open Shareable Sky Poster Card -> Copy share text -> Close
    final shareBtn = find.byKey(const Key('share-discovery-card'));
    await _waitForSheetSettled(tester, shareBtn);
    await tester.tap(shareBtn);
    await _waitForSheetSettled(
      tester,
      find.byKey(const Key('copy-idea-text-action')),
    );
    expect(find.text('SKY POSTER CARD'), findsOneWidget);
    await tester.tap(find.byKey(const Key('copy-idea-text-action')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Copied'), findsOneWidget);
    await tester.tap(find.byTooltip('Close share sheet'));
    await tester.pump(const Duration(milliseconds: 500));

    // Open Forge (MAKE IT) -> switch build shape -> copy master spec -> return
    final openForgeBtn = find.byKey(const Key('detail-open-forge'));
    await _waitForSheetSettled(tester, openForgeBtn);
    await tester.tap(openForgeBtn);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('FORGE · MAKE IT'), findsOneWidget);

    final soloMode = find.byKey(const Key('forge-mode-soloApp'));
    await _waitForSheetSettled(tester, soloMode);
    await tester.tap(soloMode);
    await tester.pump(const Duration(milliseconds: 250));

    final copySpecBtn = find.byKey(const Key('forge-copy-spec'));
    await _waitForSheetSettled(tester, copySpecBtn);
    await tester.tap(copySpecBtn);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Copied Master Build Spec'), findsOneWidget);

    await tester.tap(find.byTooltip('Back to Constellation'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 300));

    // Re-open detail and delete cleanly
    await tester.tap(find.text(evolved.title));
    await _waitForSheetSettled(
      tester,
      find.byKey(const Key('delete-discovery')),
    );
    await tester.tap(find.byKey(const Key('delete-discovery')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text(evolved.title), findsNothing);

    // Check Star Map and Kept Clouds tabs render cleanly
    await tester.tap(find.byKey(const Key('tab-star-map')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('tab-kept-clouds')));
    await tester.pump(const Duration(milliseconds: 300));

    // Return to Sky
    await tester.tap(find.byTooltip('Back to the sky'));
    await tester.pump(const Duration(milliseconds: 500));

    // 6. Settings -> Switch to Nocturne Theme Pack -> Verify live switch -> Back to Core v2
    await tester.tap(find.byKey(const Key('settings-control')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('SETTINGS'), findsOneWidget);

    final soundToggle = find.byKey(const Key('toggle-sound'));
    await _waitForSheetSettled(tester, soundToggle);
    await tester.tap(soundToggle);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(soundToggle);
    await tester.pump(const Duration(milliseconds: 250));

    final nocturneCard = find.byKey(
      const Key('pack-option-pack_theme_nocturne'),
    );
    await _waitForSheetSettled(tester, nocturneCard);
    await tester.tap(nocturneCard);
    await tester.pump(const Duration(milliseconds: 700));
    for (var i = 0; i < 20; i++) {
      if (container.read(universeRepositoryProvider).activePack?.id ==
              'pack_theme_nocturne' &&
          container.read(universeSessionProvider).visibleAtomIds.length == 12) {
        break;
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      container.read(universeRepositoryProvider).activePack?.id,
      'pack_theme_nocturne',
    );
    expect(
      container.read(universeSessionProvider).visibleAtomIds,
      hasLength(12),
    );

    // Switch back to Core Living Universe and toggle Museum Night World Event
    await tester.tap(find.byKey(const Key('settings-control')));
    await tester.pump(const Duration(milliseconds: 600));
    final coreCard = find.byKey(const Key('pack-option-pack_core_v2'));
    await _waitForSheetSettled(tester, coreCard);
    await tester.tap(coreCard);
    await tester.pump(const Duration(milliseconds: 700));
    for (var i = 0; i < 20; i++) {
      if (container.read(universeRepositoryProvider).activePack?.id ==
          'pack_core_v2') {
        break;
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      container.read(universeRepositoryProvider).activePack?.id,
      'pack_core_v2',
    );

    // 7. World Event Delta Overlay (Museum Night) -> verify badge & merged atoms -> toggle off
    await tester.tap(find.byKey(const Key('settings-control')));
    await tester.pump(const Duration(milliseconds: 600));
    final eventCard = find.byKey(const Key('world-event-event_museum_night'));
    await _waitForSheetSettled(tester, eventCard);
    await tester.tap(eventCard);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byTooltip('Back to the sky'));
    await tester.pump(const Duration(milliseconds: 600));

    for (var i = 0; i < 20; i++) {
      final count =
          container.read(universeRepositoryProvider).activePack?.atoms.length ??
          0;
      if (count > 80) break;
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      container.read(universeRepositoryProvider).activePack?.atoms.length,
      greaterThan(80),
    );
    expect(find.byKey(const Key('world-event-indicator')), findsOneWidget);

    // Restore clean baseline (event off)
    await tester.tap(find.byKey(const Key('settings-control')));
    await tester.pump(const Duration(milliseconds: 500));
    await _waitForSheetSettled(tester, eventCard);
    await tester.tap(eventCard);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byTooltip('Back to the sky'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('world-event-indicator')), findsNothing);
  });
}
