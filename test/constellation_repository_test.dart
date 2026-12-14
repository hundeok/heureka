import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heureka/core/database/app_database.dart' hide DiscoveryLineage;
import 'package:heureka/core/preferences/app_preferences_repository.dart';
import 'package:heureka/features/constellation/data/repositories/constellation_repository_impl.dart';
import 'package:heureka/features/universe/domain/entities/discovery.dart';
import 'package:heureka/features/universe/domain/entities/discovery_lineage.dart';
import 'package:heureka/features/universe/domain/entities/idea_atom.dart';

final _olderTimestamp = DateTime(2026, 12, 8, 10);
final _newerTimestamp = DateTime(2026, 12, 8, 12);

final discoveryFixture = Discovery(
  id: 'discovery-1',
  atomIds: const ['atom-a', 'atom-b'],
  title: 'Complete Discovery',
  pitch: 'A complete persistence fixture.',
  whyItWorks: 'Every product field is checked after serialization.',
  tags: const ['durable', 'local'],
  possibleForms: const ['app', 'installation'],
  noveltyScore: 0.73,
  feasibilityScore: 0.64,
  lineage: const DiscoveryLineage(
    originType: DiscoveryOriginType.curated,
    sourcePackId: 'pack_core_v2',
    ancestorAtomIds: ['atom-a', 'atom-b'],
  ),
  mutations: const [
    DiscoveryMutation(
      axis: MutationAxis.smaller,
      label: 'Make it smaller',
      title: 'Pocket Discovery',
      pitch: 'A tiny daily version.',
      whyItWorks: 'Lower friction increases daily play.',
      possibleForms: ['Widget'],
      tags: ['minimal'],
    ),
  ],
  createdAt: _newerTimestamp,
);

const atomFixture = IdeaAtom(
  id: 'pheromone_trails',
  label: 'Pheromone Trails',
  summary: 'Indirect coordination where past visitors leave fading paths.',
  category: IdeaCategory.mechanism,
  sourceName: 'Entomology',
  tags: ['swarm'],
  relatedAtomIds: [],
  rarity: AtomRarity.rare,
  novelty: 0.79,
);

void main() {
  test(
    'complete v3 Discovery round-trips, orders newest-first, and supports getById',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = ConstellationRepositoryImpl(database);

      final older = discoveryFixture.copyWith(
        id: 'discovery-older',
        title: 'Older Discovery',
        createdAt: _olderTimestamp,
      );
      await repository.saveDiscovery(older);
      await repository.saveDiscovery(discoveryFixture);

      final all = await repository.getSavedDiscoveries();
      expect(all.map((d) => d.id), ['discovery-1', 'discovery-older']);
      expect(all.first, discoveryFixture);
      expect(
        await repository.getDiscoveryById('discovery-1'),
        discoveryFixture,
      );
      expect(await repository.getDiscoveryById('missing'), isNull);
    },
  );

  test('Discovery survives closing and reopening the same file', () async {
    final directory = await Directory.systemTemp.createTemp('heureka-reopen-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/heureka.sqlite');

    var database = AppDatabase.forTesting(NativeDatabase(file));
    await ConstellationRepositoryImpl(database).saveDiscovery(discoveryFixture);
    await database.close();

    database = AppDatabase.forTesting(NativeDatabase(file));
    final loaded = await ConstellationRepositoryImpl(
      database,
    ).getSavedDiscoveries();
    await database.close();

    expect(loaded, [discoveryFixture]);
  });

  test(
    'mutated lineage chain persists, reconstructs root -> child, and deletes cleanly',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = ConstellationRepositoryImpl(database);

      final child = discoveryFixture.deriveMutation(
        discoveryFixture.mutations.first,
      );
      await repository.saveDiscovery(discoveryFixture);
      await repository.saveDiscovery(child);

      final chain = await repository.getLineageChain(child.id);
      expect(chain, hasLength(2));
      expect(chain.first.generation, 1);
      expect(chain.first.originType, DiscoveryOriginType.curated);
      expect(chain.last.generation, 2);
      expect(chain.last.parentDiscoveryId, discoveryFixture.id);
      expect(chain.last.mutationAxis, MutationAxis.smaller);

      await repository.deleteDiscovery(child.id);
      final remaining = await repository.getSavedDiscoveries();
      expect(remaining.map((d) => d.id), [discoveryFixture.id]);
      expect(await repository.getLineageChain(child.id), isEmpty);
    },
  );

  test(
    'SavedAtoms CRUD and AppPreferencesRepository persist cleanly',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final constellation = ConstellationRepositoryImpl(database);
      final prefs = DriftAppPreferencesRepository(database);

      expect(await constellation.isAtomSaved(atomFixture.id), isFalse);
      await constellation.saveAtom(atomFixture);
      expect(await constellation.isAtomSaved(atomFixture.id), isTrue);
      final savedAtoms = await constellation.getSavedAtoms();
      expect(savedAtoms, hasLength(1));
      expect(savedAtoms.single.id, atomFixture.id);
      expect(savedAtoms.single.category, atomFixture.category);
      expect(savedAtoms.single.rarity, atomFixture.rarity);
      await constellation.deleteAtom(atomFixture.id);
      expect(await constellation.isAtomSaved(atomFixture.id), isFalse);

      expect(await prefs.getActivePackId(), isNull);
      expect(await prefs.isHapticsEnabled(), isTrue);
      expect(await prefs.isSoundEnabled(), isTrue);

      await prefs.setActivePackId('pack_theme_nocturne');
      await prefs.setHapticsEnabled(false);
      await prefs.setSoundEnabled(false);
      expect(await prefs.getActivePackId(), 'pack_theme_nocturne');
      expect(await prefs.isHapticsEnabled(), isFalse);
      expect(await prefs.isSoundEnabled(), isFalse);

      await prefs.setActivePackId(null);
      expect(await prefs.getActivePackId(), isNull);
    },
  );

  test(
    'corrupt JSON or unknown future enum values degrade safely without crashing',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      await database.customStatement(
        'INSERT INTO saved_discoveries '
        '(id, atom_ids_json, title, pitch, why_it_works, tags_json, '
        'possible_forms_json, novelty_score, feasibility_score, origin_type, mutations_json) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          'corrupt-row',
          'not-valid-json',
          'Resilient Row',
          'Survives corrupt JSON.',
          'Defensive decoding prevents crashes.',
          '["ok"]',
          '["App"]',
          0.6,
          0.7,
          'future_unknown_origin',
          '{bad-json',
        ],
      );

      final loaded = await ConstellationRepositoryImpl(
        database,
      ).getSavedDiscoveries();
      expect(loaded, hasLength(1));
      expect(loaded.single.id, 'corrupt-row');
      expect(loaded.single.atomIds, isEmpty);
      expect(loaded.single.originType, DiscoveryOriginType.curated);
      expect(loaded.single.mutations, isEmpty);
    },
  );

  test(
    'historical schema v1 upgrades to v4 preserving rows, tables, and indexes',
    () async {
      final directory = await Directory.systemTemp.createTemp('heureka-v1-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/heureka-v1.sqlite');
      final fixtureDatabase = AppDatabase.forTesting(NativeDatabase(file));

      await fixtureDatabase.customStatement('DROP TABLE sync_states');
      await fixtureDatabase.customStatement('DROP TABLE cached_remote_packs');
      await fixtureDatabase.customStatement('DROP TABLE app_preferences');
      await fixtureDatabase.customStatement('DROP TABLE discovery_lineages');
      await fixtureDatabase.customStatement('DROP TABLE saved_atoms');
      await fixtureDatabase.customStatement('DROP TABLE saved_discoveries');
      await fixtureDatabase.customStatement('''
      CREATE TABLE saved_atoms (
        id TEXT NOT NULL PRIMARY KEY,
        label TEXT NOT NULL,
        summary TEXT NOT NULL,
        category TEXT NOT NULL,
        rarity TEXT NOT NULL
      )
    ''');
      await fixtureDatabase.customStatement('''
      CREATE TABLE saved_discoveries (
        id TEXT NOT NULL PRIMARY KEY,
        atom_ids_json TEXT NOT NULL,
        title TEXT NOT NULL,
        pitch TEXT NOT NULL,
        why_it_works TEXT NOT NULL,
        tags_json TEXT NOT NULL,
        possible_forms_json TEXT NOT NULL,
        novelty_score REAL NOT NULL,
        feasibility_score REAL NOT NULL,
        created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now'))
      )
    ''');
      await fixtureDatabase.customStatement(
        'INSERT INTO saved_discoveries '
        '(id, atom_ids_json, title, pitch, why_it_works, tags_json, '
        'possible_forms_json, novelty_score, feasibility_score) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          discoveryFixture.id,
          '["atom-a","atom-b"]',
          discoveryFixture.title,
          discoveryFixture.pitch,
          discoveryFixture.whyItWorks,
          '["durable","local"]',
          '["app","installation"]',
          discoveryFixture.noveltyScore,
          discoveryFixture.feasibilityScore,
        ],
      );
      await fixtureDatabase.customStatement('PRAGMA user_version = 1');
      await fixtureDatabase.close();

      final database = AppDatabase.forTesting(NativeDatabase(file));
      final loaded = await ConstellationRepositoryImpl(
        database,
      ).getSavedDiscoveries();
      final version = await database
          .customSelect('PRAGMA user_version')
          .map((row) => row.read<int>('user_version'))
          .getSingle();
      final indexes = await database
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
          .map((row) => row.read<String>('name'))
          .get();
      await DriftAppPreferencesRepository(
        database,
      ).setActivePackId('pack_core_v2');
      final prefValue = await DriftAppPreferencesRepository(
        database,
      ).getActivePackId();
      await database.close();

      expect(version, 4);
      expect(
        indexes,
        containsAll([
          'idx_saved_discoveries_created_at',
          'idx_discovery_lineages_parent_id',
          'idx_cached_remote_packs_kind',
        ]),
      );
      expect(prefValue, 'pack_core_v2');
      expect(loaded, hasLength(1));
      final restored = loaded.single;
      expect(restored.id, discoveryFixture.id);
      expect(restored.title, discoveryFixture.title);
      expect(restored.originType, DiscoveryOriginType.curated);
      expect(restored.mutations, isEmpty);
      expect(restored.createdAt, isNotNull);
    },
  );

  test('historical schema v2 upgrades to v4 without losing rows', () async {
    final directory = await Directory.systemTemp.createTemp('heureka-v2-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/heureka-v2.sqlite');
    final fixtureDatabase = AppDatabase.forTesting(NativeDatabase(file));

    await fixtureDatabase.customStatement('DROP TABLE sync_states');
    await fixtureDatabase.customStatement('DROP TABLE cached_remote_packs');
    await fixtureDatabase.customStatement('DROP TABLE app_preferences');
    await fixtureDatabase.customStatement('DROP TABLE discovery_lineages');
    await fixtureDatabase.customStatement('DROP TABLE saved_atoms');
    await fixtureDatabase.customStatement('DROP TABLE saved_discoveries');
    await fixtureDatabase.customStatement('''
      CREATE TABLE saved_atoms (
        id TEXT NOT NULL PRIMARY KEY,
        label TEXT NOT NULL,
        summary TEXT NOT NULL,
        category TEXT NOT NULL,
        rarity TEXT NOT NULL
      )
    ''');
    await fixtureDatabase.customStatement('''
      CREATE TABLE saved_discoveries (
        id TEXT NOT NULL PRIMARY KEY,
        atom_ids_json TEXT NOT NULL,
        title TEXT NOT NULL,
        pitch TEXT NOT NULL,
        why_it_works TEXT NOT NULL,
        tags_json TEXT NOT NULL,
        possible_forms_json TEXT NOT NULL,
        novelty_score REAL NOT NULL,
        feasibility_score REAL NOT NULL,
        created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now'))
      )
    ''');
    await fixtureDatabase.customStatement(
      'INSERT INTO saved_discoveries '
      '(id, atom_ids_json, title, pitch, why_it_works, tags_json, '
      'possible_forms_json, novelty_score, feasibility_score) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        'v2-row',
        '["loneliness","hyperlocal_radio"]',
        'Ghost Network',
        'Localized anonymous audio.',
        'Shared presence without social risk.',
        '["audio","social"]',
        '["App Feature"]',
        0.75,
        0.85,
      ],
    );
    await fixtureDatabase.customStatement('PRAGMA user_version = 2');
    await fixtureDatabase.close();

    final database = AppDatabase.forTesting(NativeDatabase(file));
    final repo = ConstellationRepositoryImpl(database);
    final loaded = await repo.getSavedDiscoveries();
    final version = await database
        .customSelect('PRAGMA user_version')
        .map((row) => row.read<int>('user_version'))
        .getSingle();

    await repo.saveDiscovery(discoveryFixture);
    final afterSave = await repo.getSavedDiscoveries();
    await database.close();

    expect(version, 4);
    expect(loaded.map((d) => d.id), ['v2-row']);
    expect(afterSave.map((d) => d.id), containsAll(['v2-row', 'discovery-1']));
  });

  test(
    'historical schema v3 upgrades to v4 preserving rows and adding remote cache tables',
    () async {
      final directory = await Directory.systemTemp.createTemp('heureka-v3-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/heureka-v3.sqlite');
      final fixtureDatabase = AppDatabase.forTesting(NativeDatabase(file));

      await ConstellationRepositoryImpl(
        fixtureDatabase,
      ).saveDiscovery(discoveryFixture);
      await DriftAppPreferencesRepository(
        fixtureDatabase,
      ).setActiveEventIds({'event_museum_night'});
      await fixtureDatabase.customStatement('DROP TABLE sync_states');
      await fixtureDatabase.customStatement('DROP TABLE cached_remote_packs');
      await fixtureDatabase.customStatement('PRAGMA user_version = 3');
      await fixtureDatabase.close();

      final database = AppDatabase.forTesting(NativeDatabase(file));
      final loaded = await ConstellationRepositoryImpl(
        database,
      ).getSavedDiscoveries();
      final restoredEvents = await DriftAppPreferencesRepository(
        database,
      ).getActiveEventIds();
      final version = await database
          .customSelect('PRAGMA user_version')
          .map((row) => row.read<int>('user_version'))
          .getSingle();
      await database.close();

      expect(version, 4);
      expect(loaded.map((d) => d.id), [discoveryFixture.id]);
      expect(restoredEvents, {'event_museum_night'});
    },
  );
}
