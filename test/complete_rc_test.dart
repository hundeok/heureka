import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:heureka/core/l10n/sky_content_l10n.dart';
import 'package:heureka/core/l10n/sky_locale.dart';
import 'package:heureka/core/l10n/sky_strings.dart';
import 'package:heureka/features/forge/domain/entities/forge_spec.dart';
import 'package:heureka/features/forge/domain/services/forge_spec_synthesizer.dart';
import 'package:heureka/features/settings/presentation/pages/settings_page.dart';
import 'package:heureka/features/universe/domain/entities/discovery.dart';
import 'package:heureka/features/universe/domain/entities/idea_atom.dart';
import 'package:heureka/features/universe/domain/entities/pack_manifest.dart';
import 'package:heureka/features/universe/domain/entities/world_event.dart';
import 'package:heureka/features/universe/domain/services/collision_grammar_resolver.dart';
import 'package:heureka/features/universe/presentation/providers/universe_provider.dart';

void main() {
  group('Pass 14 Complete RC — Density, Daily Signals, Gen 2+ & Bilingual', () {
    test('default phone session capacity is balanced at 20 clouds', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(universeSessionProvider).maxVisibleClouds, 20);
    });

    test(
      'PackManifest sorts dailyDrop signals newest-first ahead of curated',
      () {
        final manifest = PackManifest(
          manifestVersion: 2,
          defaultPackId: 'pack_core_v2',
          packs: const [],
          events: [
            const WorldEvent(
              id: 'event_museum_night',
              title: 'Museum Night',
              subtitle: 'After hours.',
              packId: 'pack_event_museum_night',
              kind: WorldEventKind.museumNight,
            ),
            WorldEvent(
              id: 'event_daily_20261220',
              title: 'Daily Signal · 2026-12-20',
              subtitle: '7 freshly distilled ideas.',
              packId: 'pack_daily_20261220',
              kind: WorldEventKind.dailyDrop,
              startsAt: DateTime.utc(2026, 12, 20),
            ),
            WorldEvent(
              id: 'event_daily_20261222',
              title: 'Daily Signal · 2026-12-22',
              subtitle: '7 freshly distilled ideas.',
              packId: 'pack_daily_20261222',
              kind: WorldEventKind.dailyDrop,
              startsAt: DateTime.utc(2026, 12, 22),
            ),
          ],
        );

        expect(manifest.latestDailyEvent?.id, 'event_daily_20261222');
        expect(manifest.sortedEvents.map((e) => e.id).toList(), [
          'event_daily_20261222',
          'event_daily_20261220',
          'event_museum_night',
        ]);
      },
    );

    test(
      'Gen 2+ recursive collision avoids generic Evolved/Mutates template copy',
      () {
        const resolver = CollisionGrammarResolver();
        const parent = Discovery(
          id: 'disc_organic_displays',
          atomIds: ['ambient_computing', 'bioluminescence'],
          title: 'Organic Displays',
          pitch: 'Living interfaces that glow based on data.',
          whyItWorks: 'Bio-luminescent algae respond to environmental rhythms.',
          tags: ['hardware', 'bio'],
          possibleForms: ['Hardware', 'Art Installation'],
          noveltyScore: 0.88,
          feasibilityScore: 0.56,
        );
        const catalyst = IdeaAtom(
          id: 'deep_sea_ecology',
          label: 'Deep-sea Ecology',
          summary:
              'High-pressure abyssal ecosystems lit only by rare living sparks.',
          category: IdeaCategory.worldview,
          sourceName: 'HEUREKA',
          tags: ['nature'],
          relatedAtomIds: [],
          rarity: AtomRarity.rare,
          novelty: 0.84,
        );

        final evolved = resolver.resolveRecursive(
          discoveryCloud: parent,
          catalyst: catalyst,
        );

        expect(evolved.title.startsWith('Evolved '), isFalse);
        expect(evolved.pitch.contains('Mutates '), isFalse);
        expect(evolved.lineage?.generation, 2);
      },
    );

    test(
      'ForgeSpecSynthesizer produces full native Korean spec & Markdown',
      () {
        const synthesizer = ForgeSpecSynthesizer();
        const discovery = Discovery(
          id: 'disc_test_ko',
          atomIds: ['ambient_computing', 'bioluminescence'],
          title: '데스크 타이드 바이알',
          pitch: '읽지 않은 숫자 대신 은은한 빛의 조수로 받은편지함의 평온을 비추는 유리병.',
          whyItWorks: '복잡한 대시보드를 책상 위 한 번의 시선으로 응축합니다.',
          tags: ['하드웨어', '평온'],
          possibleForms: ['데스크 오브제'],
          noveltyScore: 0.86,
          feasibilityScore: 0.68,
        );

        final spec = synthesizer.synthesize(
          discovery: discovery,
          seedAtomLabels: const ['앰비언트 컴퓨팅', '생체 발광'],
          mode: ForgeBuildMode.weekendPrototype,
          isKorean: true,
        );
        final markdown = spec.toMarkdownHandoff(isKorean: true);

        expect(spec.oneLineDefinition, contains('데스크 타이드 바이알'));
        expect(spec.firstValidationQuestion, contains('60초'));
        expect(markdown, contains('# 빌드 스펙: 데스크 타이드 바이알'));
        expect(markdown, contains('## 4. MVP 핵심 범위'));
      },
    );

    test(
      'SkyContentL10n localizes Daily Signal event titles & subtitles in Korean',
      () {
        const l10n = SkyContentL10n.empty;
        const daily = WorldEvent(
          id: 'event_daily_20261222',
          title: 'Daily Signal · 2026-12-22',
          subtitle:
              '7 freshly distilled ideas from science, design, and culture.',
          packId: 'pack_daily_20261222',
          kind: WorldEventKind.dailyDrop,
        );

        expect(l10n.eventTitle(daily, SkyLanguage.ko), '오늘의 시그널 · 2026-12-22');
        expect(l10n.eventSubtitle(daily, SkyLanguage.ko), contains('7개'));
      },
    );

    testWidgets('SettingsPage switches UI cleanly between Korean and English', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: SettingsPage())),
      );
      await tester.pumpAndSettle();

      // Default test locale is English
      expect(find.text('Shape your sky'), findsOneWidget);

      // Tap Korean segment
      await tester.tap(find.byKey(const Key('lang-ko')));
      await tester.pumpAndSettle();

      expect(find.text('나만의 하늘 다듬기'), findsOneWidget);
      expect(find.text(SkyStrings.korean.sectionUniversePack), findsOneWidget);

      // Tap English segment back
      await tester.tap(find.byKey(const Key('lang-en')));
      await tester.pumpAndSettle();

      expect(find.text('Shape your sky'), findsOneWidget);
    });

    test(
      'bundled assets/data/l10n_ko.json parses with 100% atom/discovery/mutation coverage',
      () {
        final raw = File('assets/data/l10n_ko.json').readAsStringSync();
        final decoded = (json.decode(raw) as Map).map(
          (k, v) => MapEntry(k.toString(), v),
        );
        final l10n = SkyContentL10n.fromJson(decoded);

        expect(l10n.atoms.length, 115);
        expect(l10n.discoveries.length, 72);
        expect(l10n.mutations.length, 216);
        expect(l10n.atoms['bioluminescence']?.label, isNotEmpty);
        expect(l10n.discoveries.values.first.title, isNotEmpty);
      },
    );

    test('KoJosa selects natural Korean particles with no raw parentheses', () {
      expect(KoJosa.and('생물 발광'), '생물 발광과');
      expect(KoJosa.and('앰비언트 컴퓨팅'), '앰비언트 컴퓨팅과');
      expect(KoJosa.and('심해 생태계'), '심해 생태계와');
      expect(KoJosa.obj('"책상 위 조수 유리병"'), '"책상 위 조수 유리병"을');
      expect(KoJosa.obj('"유기 발광 디스플레이"'), '"유기 발광 디스플레이"를');
      expect(
        SkyStrings.korean.savedSynthesisBanner('책상 위 조수 유리병'),
        isNot(contains('을(를)')),
      );
      expect(
        SkyStrings.korean.anchoredAtomBanner('심해 생태계'),
        '"심해 생태계"를 내 궤도에 고정했어요',
      );
    });
  });
}
