import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _asMap(Object? value) =>
    Map<String, Object?>.from(value! as Map);

List<Map<String, Object?>> _asMapList(Object? value) =>
    (value! as List).map(_asMap).toList(growable: false);

void main() {
  group('Data Quality Validation — Legacy Pack v1', () {
    late Map<String, Object?> pack;

    setUpAll(() {
      final file = File('assets/data/universe_pack_v1.json');
      pack = _asMap(json.decode(file.readAsStringSync()));
    });

    test('Has meaningful number of atoms, edges, and discoveries', () {
      final atoms = _asMapList(pack['atoms']);
      final edges = _asMapList(pack['edges']);
      final discoveries = _asMapList(pack['discoveries']);

      expect(atoms.length, inInclusiveRange(36, 50));
      expect(edges.length, inInclusiveRange(70, 150));
      expect(discoveries.length, inInclusiveRange(18, 25));
    });

    test('No duplicate IDs in atoms or discoveries', () {
      final atoms = _asMapList(pack['atoms']);
      final discoveries = _asMapList(pack['discoveries']);

      final atomIds = atoms.map((a) => a['id']! as String).toSet();
      expect(atomIds.length, atoms.length);

      final discIds = discoveries.map((d) => d['id']! as String).toSet();
      expect(discIds.length, discoveries.length);
    });

    test('No edge or discovery references a missing atom', () {
      final atomIds = _asMapList(
        pack['atoms'],
      ).map((a) => a['id']! as String).toSet();

      for (final edge in _asMapList(pack['edges'])) {
        expect(atomIds, contains(edge['sourceAtomId']! as String));
        expect(atomIds, contains(edge['targetAtomId']! as String));
      }

      for (final disc in _asMapList(pack['discoveries'])) {
        final ids = (disc['atomIds']! as List).cast<String>();
        for (final id in ids) {
          expect(atomIds, contains(id));
        }
      }
    });

    test('No duplicate normalized edges and scores show variance', () {
      final edges = _asMapList(pack['edges']);
      final seen = <String>{};
      for (final edge in edges) {
        final src = edge['sourceAtomId']! as String;
        final tgt = edge['targetAtomId']! as String;
        final key = src.compareTo(tgt) < 0 ? '$src::$tgt' : '$tgt::$src';
        expect(seen.add(key), isTrue, reason: 'Duplicate edge $key');
        final weight = (edge['weight']! as num).toDouble();
        expect(weight, inInclusiveRange(0.0, 1.0));
      }

      final atomNovelties = _asMapList(
        pack['atoms'],
      ).map((a) => (a['novelty']! as num).toDouble()).toSet();
      final discNovelties = _asMapList(
        pack['discoveries'],
      ).map((d) => (d['noveltyScore']! as num).toDouble()).toSet();
      final discFeas = _asMapList(
        pack['discoveries'],
      ).map((d) => (d['feasibilityScore']! as num).toDouble()).toSet();

      expect(atomNovelties.length, greaterThan(5));
      expect(discNovelties.length, greaterThan(5));
      expect(discFeas.length, greaterThan(5));
    });
  });

  group('Data Quality Validation — Manifest & v2 Packs', () {
    late Map<String, Object?> manifest;
    late Map<String, Object?> coreV2;
    late Map<String, Object?> nocturne;
    late Map<String, Object?> museumNight;

    setUpAll(() {
      manifest = _asMap(
        json.decode(File('assets/data/pack_manifest.json').readAsStringSync()),
      );
      coreV2 = _asMap(
        json.decode(
          File('assets/data/universe_pack_v2.json').readAsStringSync(),
        ),
      );
      nocturne = _asMap(
        json.decode(
          File('assets/data/pack_theme_nocturne.json').readAsStringSync(),
        ),
      );
      museumNight = _asMap(
        json.decode(
          File('assets/data/pack_event_museum_night.json').readAsStringSync(),
        ),
      );
    });

    test(
      'Manifest lists 4 valid packs + World Events matching asset files and counts',
      () {
        expect(manifest['manifestVersion'], 2);
        final defaultPackId = manifest['defaultPackId']! as String;
        final packs = _asMapList(manifest['packs']);
        expect(packs, hasLength(4));
        expect(packs.any((p) => p['id'] == defaultPackId), isTrue);
        expect(packs.any((p) => p['kind'] == 'theme'), isTrue);
        expect(packs.any((p) => p['kind'] == 'event'), isTrue);

        final events = _asMapList(manifest['events']);
        expect(events, hasLength(1));
        expect(events.first['packId'], 'pack_event_museum_night');

        for (final entry in packs) {
          final assetPath = entry['assetPath']! as String;
          final file = File(assetPath);
          expect(
            file.existsSync(),
            isTrue,
            reason: 'Missing asset: $assetPath',
          );
          final data = _asMap(json.decode(file.readAsStringSync()));
          expect(entry['id'], data['id']);
          expect(entry['atomCount'], _asMapList(data['atoms']).length);
          expect(entry['edgeCount'], _asMapList(data['edges']).length);
          expect(
            entry['discoveryCount'],
            _asMapList(data['discoveries']).length,
          );
        }
      },
    );

    test(
      'Core v2 pack meets scale, all-11-category coverage, and editorial hygiene',
      () {
        expect(coreV2['schemaVersion'], 2);
        final atoms = _asMapList(coreV2['atoms']);
        final edges = _asMapList(coreV2['edges']);
        final discoveries = _asMapList(coreV2['discoveries']);

        expect(atoms.length, 80);
        expect(edges.length, greaterThanOrEqualTo(200));
        expect(discoveries.length, 50);

        final categories = atoms.map((a) => a['category']! as String).toSet();
        expect(categories, hasLength(11));

        final sources = atoms.map((a) => a['sourceName']! as String).toSet();
        expect(sources, isNot(contains('HEUREKA Curated')));
        expect(sources.length, greaterThanOrEqualTo(25));
      },
    );

    test(
      'Every v2 pack (core + Nocturne theme + Museum Night event) has >= 2 traversable edges per atom and 100% bespoke unique mutations',
      () {
        for (final pack in [coreV2, nocturne, museumNight]) {
          final packId = pack['id']! as String;
          final atoms = _asMapList(pack['atoms']);
          final edges = _asMapList(pack['edges']);
          final discoveries = _asMapList(pack['discoveries']);

          final traversable = <String, int>{
            for (final atom in atoms) atom['id']! as String: 0,
          };
          final incoming = <String, int>{
            for (final atom in atoms) atom['id']! as String: 0,
          };
          for (final edge in edges) {
            final src = edge['sourceAtomId']! as String;
            final tgt = edge['targetAtomId']! as String;
            traversable[src] = (traversable[src] ?? 0) + 1;
            incoming[tgt] = (incoming[tgt] ?? 0) + 1;
            if (edge['directionality'] == 'bidirectional') {
              traversable[tgt] = (traversable[tgt] ?? 0) + 1;
              incoming[src] = (incoming[src] ?? 0) + 1;
            }
          }
          for (final entry in traversable.entries) {
            expect(
              entry.value,
              greaterThanOrEqualTo(2),
              reason: '[$packId] Atom ${entry.key} has < 2 outgoing edges.',
            );
            expect(
              incoming[entry.key],
              greaterThanOrEqualTo(1),
              reason: '[$packId] Atom ${entry.key} has 0 incoming edges.',
            );
          }

          final seenPairs = <String>{};
          final seenMutationTitles = <String>{};
          final allAxes = <String>{};
          for (final d in discoveries) {
            final ids = (d['atomIds']! as List).cast<String>().toList()..sort();
            final pairKey = '${ids[0]}::${ids[1]}';
            expect(seenPairs.add(pairKey), isTrue);
            expect(d['originType'], 'curated');

            final mutations = _asMapList(d['mutations']);
            expect(mutations, hasLength(3));
            final axes = mutations.map((m) => m['axis']! as String).toSet();
            expect(axes, hasLength(3));
            allAxes.addAll(axes);

            for (final mut in mutations) {
              final title = mut['title']! as String;
              expect(
                seenMutationTitles.add(title),
                isTrue,
                reason: '[$packId] Duplicate mutation title: $title',
              );
              expect(
                title.contains(': Playable Edition'),
                isFalse,
                reason: '[$packId] Boilerplate mutation detected: $title',
              );
              expect(
                title.startsWith('After-Hours '),
                isFalse,
                reason: '[$packId] Boilerplate mutation detected: $title',
              );
            }
          }
          expect(
            allAxes.length,
            7,
            reason: '[$packId] All 7 MutationAxis values should be used.',
          );
        }
      },
    );
  });
}
