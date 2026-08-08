import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Data Quality Validation', () {
    late Map<String, dynamic> pack;

    setUpAll(() {
      final file = File('assets/data/universe_pack_v1.json');
      final jsonStr = file.readAsStringSync();
      pack = json.decode(jsonStr) as Map<String, dynamic>;
    });

    test('Has meaningful number of atoms, edges, and discoveries', () {
      final atoms = pack['atoms'] as List;
      final edges = pack['edges'] as List;
      final discoveries = pack['discoveries'] as List;

      expect(
        atoms.length >= 36 && atoms.length <= 50,
        isTrue,
        reason: 'Must have 36-50 atoms',
      );
      expect(
        edges.length >= 70 && edges.length <= 150,
        isTrue,
        reason: 'Must have 70-150 edges',
      );
      expect(
        discoveries.length >= 18 && discoveries.length <= 25,
        isTrue,
        reason: 'Must have 18-25 discoveries',
      );
    });

    test('No duplicate IDs in atoms or discoveries', () {
      final atoms = pack['atoms'] as List;
      final discoveries = pack['discoveries'] as List;

      final atomIds = atoms.map((a) => a['id'] as String).toSet();
      expect(atomIds.length, atoms.length, reason: 'Duplicate atom IDs found');

      final discIds = discoveries.map((d) => d['id'] as String).toSet();
      expect(
        discIds.length,
        discoveries.length,
        reason: 'Duplicate discovery IDs found',
      );
    });

    test('No edge references a missing atom', () {
      final atoms = pack['atoms'] as List;
      final edges = pack['edges'] as List;
      final atomIds = atoms.map((a) => a['id'] as String).toSet();

      for (var edge in edges) {
        expect(
          atomIds.contains(edge['sourceAtomId']),
          isTrue,
          reason: 'Edge source ${edge['sourceAtomId']} not found',
        );
        expect(
          atomIds.contains(edge['targetAtomId']),
          isTrue,
          reason: 'Edge target ${edge['targetAtomId']} not found',
        );
      }
    });

    test('No discovery references a missing atom', () {
      final atoms = pack['atoms'] as List;
      final discoveries = pack['discoveries'] as List;
      final atomIds = atoms.map((a) => a['id'] as String).toSet();

      for (var disc in discoveries) {
        final ids = disc['atomIds'] as List;
        for (var id in ids) {
          expect(
            atomIds.contains(id),
            isTrue,
            reason: 'Discovery atom $id not found',
          );
        }
      }
    });

    test('No filler text in IDs or Labels', () {
      final atoms = pack['atoms'] as List;
      for (var atom in atoms) {
        final id = atom['id'] as String;
        final label = atom['label'] as String;

        expect(id.contains('filler'), isFalse, reason: 'Filler ID found');
        expect(
          label.startsWith('Concept '),
          isFalse,
          reason: 'Filler label found',
        );
      }
    });

    test('Every atom has multiple tags or meaningful tags', () {
      final atoms = pack['atoms'] as List;
      for (var atom in atoms) {
        final tags = atom['tags'] as List;
        expect(
          tags.length >= 2,
          isTrue,
          reason: 'Atom ${atom['id']} has fewer than 2 tags',
        );
      }
    });

    test(
      'Discoveries contain full explanations (pitch, whyItWorks, forms)',
      () {
        final discoveries = pack['discoveries'] as List;
        for (var disc in discoveries) {
          final title = disc['title'] as String?;
          final pitch = disc['pitch'] as String?;
          final why = disc['whyItWorks'] as String?;
          final forms = disc['possibleForms'] as List?;

          expect(
            title != null && title.isNotEmpty,
            isTrue,
            reason: 'Discovery ${disc['id']} missing title',
          );
          expect(
            pitch != null && pitch.isNotEmpty,
            isTrue,
            reason: 'Discovery ${disc['id']} missing pitch',
          );
          expect(
            why != null && why.isNotEmpty,
            isTrue,
            reason: 'Discovery ${disc['id']} missing whyItWorks',
          );
          expect(
            forms != null && forms.isNotEmpty,
            isTrue,
            reason: 'Discovery ${disc['id']} missing forms',
          );
        }
      },
    );
    test('Edges have explicit directionality and valid weights', () {
      final edges = pack['edges'] as List;
      for (var edge in edges) {
        expect(
          edge.containsKey('directionality'),
          isTrue,
          reason: 'Edge missing directionality',
        );
        expect(
          ['directed', 'bidirectional'].contains(edge['directionality']),
          isTrue,
          reason: 'Invalid directionality',
        );
        expect(
          edge['weight'] >= 0.0 && edge['weight'] <= 1.0,
          isTrue,
          reason: 'Weight out of bounds',
        );
      }
    });

    test('No duplicate bidirectional edges', () {
      final edges = pack['edges'] as List;
      final seen = <String>{};

      for (var edge in edges) {
        final src = edge['sourceAtomId'];
        final tgt = edge['targetAtomId'];
        final minId = src.compareTo(tgt) < 0 ? src : tgt;
        final maxId = src.compareTo(tgt) < 0 ? tgt : src;

        final key = '$minId::$maxId';
        expect(
          seen.contains(key),
          isFalse,
          reason: 'Duplicate edge found for pair $key',
        );
        seen.add(key);
      }
    });

    test('Scores show variance (not hardcoded uniform values)', () {
      final atoms = pack['atoms'] as List;
      final discoveries = pack['discoveries'] as List;

      final atomNovelties = atoms
          .map((a) => (a['novelty'] as num).toDouble())
          .toSet();
      expect(
        atomNovelties.length > 5,
        isTrue,
        reason: 'Atom novelty scores are too uniform. Add spread.',
      );

      final discNovelties = discoveries
          .map((d) => (d['noveltyScore'] as num).toDouble())
          .toSet();
      expect(
        discNovelties.length > 5,
        isTrue,
        reason: 'Discovery novelty scores are too uniform. Add spread.',
      );

      final discFeasibilities = discoveries
          .map((d) => (d['feasibilityScore'] as num).toDouble())
          .toSet();
      expect(
        discFeasibilities.length > 5,
        isTrue,
        reason: 'Discovery feasibility scores are too uniform. Add spread.',
      );
    });
  });
}
