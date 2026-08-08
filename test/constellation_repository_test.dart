import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heureka/core/database/app_database.dart';
import 'package:heureka/features/constellation/data/repositories/constellation_repository_impl.dart';
import 'package:heureka/features/universe/domain/entities/discovery.dart';

const discoveryFixture = Discovery(
  id: 'discovery-1',
  atomIds: ['atom-a', 'atom-b'],
  title: 'Complete Discovery',
  pitch: 'A complete persistence fixture.',
  whyItWorks: 'Every product field is checked after serialization.',
  tags: ['durable', 'local'],
  possibleForms: ['app', 'installation'],
  noveltyScore: 0.73,
  feasibilityScore: 0.64,
);

void main() {
  test(
    'complete Discovery round-trips through an in-memory database',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = ConstellationRepositoryImpl(database);

      await repository.saveDiscovery(discoveryFixture);

      expect(await repository.getSavedDiscoveries(), [discoveryFixture]);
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

  test('historical schema v1 upgrades to v2 without losing rows', () async {
    final directory = await Directory.systemTemp.createTemp('heureka-v1-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/heureka-v1.sqlite');
    final fixtureDatabase = AppDatabase.forTesting(NativeDatabase(file));

    // Recreate the exact archived v1 schema independently of generated tables.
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
    await database.close();

    expect(version, 2);
    expect(loaded, [discoveryFixture]);
  });
}
