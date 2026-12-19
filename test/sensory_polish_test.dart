import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:heureka/app/theme/universe_theme.dart';
import 'package:heureka/core/database/app_database.dart' hide DiscoveryLineage;
import 'package:heureka/core/preferences/app_preferences_repository.dart';
import 'package:heureka/core/providers/feedback_provider.dart';
import 'package:heureka/core/services/feedback_service.dart';
import 'package:heureka/core/services/sky_share_service.dart';
import 'package:heureka/features/discovery/presentation/widgets/sky_share_card_sheet.dart';
import 'package:heureka/features/universe/domain/entities/discovery.dart';
import 'package:heureka/features/universe/domain/entities/discovery_lineage.dart';
import 'package:heureka/features/universe/presentation/providers/universe_provider.dart';

class _FakeShareService extends SkyShareService {
  const _FakeShareService({required this.result, required this.onShared});

  final bool result;
  final void Function(String fileName, int byteCount, String caption) onShared;

  @override
  Future<bool> sharePosterImage({
    required Uint8List pngBytes,
    required String fileName,
    required String caption,
  }) async {
    onShared(fileName, pngBytes.length, caption);
    return result;
  }
}

Discovery _sampleDiscovery() => const Discovery(
  id: 'disc_solar_choir',
  atomIds: ['solar_glass', 'cathedral_echo'],
  title: 'Solar Choir',
  pitch:
      'A dawn-powered acoustic pavilion that translates sunlight shifts into harmonic glass chords.',
  whyItWorks:
      'Pairs passive daylight harvesting with resonant spatial acoustics.',
  tags: ['light', 'sound', 'architecture'],
  possibleForms: ['Interactive Pavilion', 'Mobile Sound Toy', 'Art Film'],
  noveltyScore: 0.88,
  feasibilityScore: 0.72,
  originType: DiscoveryOriginType.mutated,
  lineage: DiscoveryLineage(
    originType: DiscoveryOriginType.mutated,
    parentDiscoveryId: 'disc_root',
    generation: 2,
    mutationAxis: MutationAxis.physical,
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FeedbackService bespoke Sky audio bridge', () {
    const channel = MethodChannel('com.heureka/audio_test');
    final playedAssets = <String>[];

    setUp(() {
      playedAssets.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            if (call.method == 'play') {
              final args = call.arguments as Map<Object?, Object?>;
              playedAssets.add(args['asset']! as String);
              return true;
            }
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test(
      'dispatches distinct Sky WAV assets for every tactile event',
      () async {
        final service = FeedbackService(
          hapticsEnabled: false,
          audioChannel: channel,
        );

        service.tapCloud();
        service.collisionSpark();
        service.mutateIdea();
        service.keepOrbit();
        service.saveDiscovery();
        await Future<void>.delayed(Duration.zero);

        expect(playedAssets, [
          FeedbackService.tapCloudAsset,
          FeedbackService.collisionSparkAsset,
          FeedbackService.mutateChimeAsset,
          FeedbackService.keepOrbitAsset,
          FeedbackService.saveConstellationAsset,
        ]);
      },
    );

    test('stays silent when soundEnabled is false', () async {
      final service = FeedbackService(
        hapticsEnabled: false,
        soundEnabled: false,
        audioChannel: channel,
      );

      service.tapCloud();
      service.collisionSpark();
      await Future<void>.delayed(Duration.zero);

      expect(playedAssets, isEmpty);
    });
  });

  group('SkyOnboardingController & preference persistence', () {
    test('progresses hidden -> tapCloud -> dragToCollide -> completed', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(skyOnboardingProvider), SkyOnboardingStage.hidden);

      container
          .read(skyOnboardingProvider.notifier)
          .startIfNeeded(alreadyCompleted: false);
      expect(
        container.read(skyOnboardingProvider),
        SkyOnboardingStage.tapCloud,
      );

      container.read(skyOnboardingProvider.notifier).onCloudTapped();
      expect(
        container.read(skyOnboardingProvider),
        SkyOnboardingStage.dragToCollide,
      );

      container.read(skyOnboardingProvider.notifier).complete();
      expect(
        container.read(skyOnboardingProvider),
        SkyOnboardingStage.completed,
      );

      container.read(skyOnboardingProvider.notifier).replay();
      expect(
        container.read(skyOnboardingProvider),
        SkyOnboardingStage.tapCloud,
      );
    });

    test('skips directly to completed when alreadyCompleted is true', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(skyOnboardingProvider.notifier)
          .startIfNeeded(alreadyCompleted: true);
      expect(
        container.read(skyOnboardingProvider),
        SkyOnboardingStage.completed,
      );
    });

    test('persists onboarding completion flag in Drift preferences', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final prefs = DriftAppPreferencesRepository(db);

      expect(await prefs.hasCompletedOnboarding(), isFalse);
      await prefs.setOnboardingCompleted(true);
      expect(await prefs.hasCompletedOnboarding(), isTrue);
      await prefs.setOnboardingCompleted(false);
      expect(await prefs.hasCompletedOnboarding(), isFalse);
    });
  });

  group('Shareable Sky Poster Card', () {
    test('formats clean share caption with collision ingredients & forms', () {
      final caption = formatDiscoveryShareText(_sampleDiscovery(), const [
        'Solar Glass',
        'Cathedral Echo',
      ]);

      expect(caption, contains('✦ Solar Choir'));
      expect(caption, contains('Born from: Solar Glass ✦ Cathedral Echo'));
      expect(
        caption,
        contains('Possible forms: Interactive Pavilion · Mobile Sound Toy'),
      );
      expect(caption, contains('Discovered in HEUREKA'));
    });

    testWidgets('renders 4:5 poster card and handles Copy Text cleanly', (
      tester,
    ) async {
      final fakeShare = _FakeShareService(result: true, onShared: (_, _, _) {});

      await tester.pumpWidget(
        ProviderScope(
          overrides: [skyShareServiceProvider.overrideWithValue(fakeShare)],
          child: MaterialApp(
            theme: HeurekaTokens.materialTheme(),
            home: Scaffold(
              body: SkyShareCardSheet(
                discovery: _sampleDiscovery(),
                ingredientLabels: const ['Solar Glass', 'Cathedral Echo'],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('SKY POSTER CARD'), findsOneWidget);
      expect(find.text('Solar Choir'), findsOneWidget);
      expect(find.text('Solar Glass  ✦  Cathedral Echo'), findsOneWidget);
      expect(find.text('EVOLVED IDEA · GEN 2'), findsOneWidget);
      expect(find.byKey(const Key('share-poster-action')), findsOneWidget);

      final copyBtn = find.byKey(const Key('copy-idea-text-action'));
      await tester.ensureVisible(copyBtn);
      await tester.tap(copyBtn);
      await tester.pumpAndSettle();

      expect(find.text('Copied'), findsOneWidget);
      expect(find.byKey(const Key('share-status-message')), findsOneWidget);
    });
  });
}
