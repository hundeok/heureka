import 'package:flutter_test/flutter_test.dart';
import 'package:heureka/features/universe/data/repositories/universe_repository_impl.dart';
import 'package:heureka/features/universe/domain/entities/atom_edge.dart';
import 'package:heureka/features/universe/domain/entities/discovery.dart';
import 'package:heureka/features/universe/domain/entities/discovery_lineage.dart';
import 'package:heureka/features/universe/domain/entities/idea_atom.dart';
import 'package:heureka/features/universe/domain/services/collision_grammar_resolver.dart';

IdeaAtom _atom({
  required String id,
  required String label,
  required IdeaCategory category,
  AtomRarity rarity = AtomRarity.common,
  double novelty = 0.5,
}) {
  return IdeaAtom(
    id: id,
    label: label,
    summary: 'Structured summary for $label.',
    category: category,
    sourceName: 'Test Source',
    tags: [category.name, 'test'],
    relatedAtomIds: const [],
    rarity: rarity,
    novelty: novelty,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const resolver = CollisionGrammarResolver();

  group('CollisionGrammarResolver', () {
    test('Tier 1 curated exact discovery always takes precedence', () {
      final a = _atom(
        id: 'ambient_computing',
        label: 'Ambient Computing',
        category: IdeaCategory.technology,
      );
      final b = _atom(
        id: 'bioluminescence',
        label: 'Bioluminescence',
        category: IdeaCategory.technology,
        rarity: AtomRarity.legendary,
      );
      const exact = Discovery(
        id: 'curated_1',
        atomIds: ['ambient_computing', 'bioluminescence'],
        title: 'Organic Displays',
        pitch: 'Living interfaces.',
        whyItWorks: 'Bio-luminescent light.',
        tags: ['bio'],
        possibleForms: ['Hardware'],
        noveltyScore: 0.95,
        feasibilityScore: 0.4,
      );

      final result = resolver.resolve(
        first: a,
        second: b,
        exactDiscovery: exact,
        sourcePackId: 'pack_core_v2',
      );

      expect(result, isNotNull);
      expect(result!.id, 'curated_1');
      expect(result.originType, DiscoveryOriginType.curated);
      expect(result.lineage?.sourcePackId, 'pack_core_v2');
      expect(result.lineage?.generation, 1);
    });

    test(
      'Tier 2 synthesizes deterministic pair-order-independent discoveries across layers',
      () {
        final human = _atom(
          id: 'sleep_debt',
          label: 'Sleep Debt',
          category: IdeaCategory.problem,
          novelty: 0.4,
        );
        final visual = _atom(
          id: 'ancient_maps',
          label: 'Ancient Maps',
          category: IdeaCategory.visualMotif,
          rarity: AtomRarity.rare,
          novelty: 0.7,
        );

        final ab = resolver.resolve(
          first: human,
          second: visual,
          sourcePackId: 'pack_core_v2',
        );
        final ba = resolver.resolve(
          first: visual,
          second: human,
          sourcePackId: 'pack_core_v2',
        );

        expect(ab, isNotNull);
        expect(ba, equals(ab));
        expect(ab!.id, 'syn::ancient_maps::sleep_debt');
        expect(ab.originType, DiscoveryOriginType.synthesized);
        expect(ab.title.contains('+'), isFalse);
        expect(ab.noveltyScore, inInclusiveRange(0.0, 1.0));
        expect(ab.feasibilityScore, inInclusiveRange(0.0, 1.0));
        expect(ab.mutations, hasLength(3));
        expect(ab.lineage?.sourcePackId, 'pack_core_v2');
        expect(ab.lineage?.generation, 1);
      },
    );

    test(
      'constraint and business-model atoms use dedicated natural phrasing',
      () {
        final constraint = _atom(
          id: 'once_a_day',
          label: 'Once a Day',
          category: IdeaCategory.constraint,
        );
        final problem = _atom(
          id: 'decision_fatigue',
          label: 'Decision Fatigue',
          category: IdeaCategory.problem,
        );
        final model = _atom(
          id: 'patronage_circle',
          label: 'Patronage Circle',
          category: IdeaCategory.businessModel,
        );
        final form = _atom(
          id: 'field_recording',
          label: 'Field Recording',
          category: IdeaCategory.medium,
        );

        final cResult = resolver.resolve(first: constraint, second: problem)!;
        expect(cResult.pitch, contains('"Once a Day"'));
        expect(cResult.pitch, isNot(contains('Uses Once a Day as')));

        final mResult = resolver.resolve(first: model, second: form)!;
        expect(mResult.pitch, contains('Patronage Circle'));
        expect(mResult.possibleForms, contains('Field Recording'));
      },
    );

    test(
      'unconnected same-layer atoms return null to preserve tactile bounce',
      () {
        final first = _atom(
          id: 'loneliness',
          label: 'Loneliness',
          category: IdeaCategory.emotion,
        );
        final second = _atom(
          id: 'sleep_debt',
          label: 'Sleep Debt',
          category: IdeaCategory.problem,
        );

        expect(resolver.isGrammarCompatible(first, second), isFalse);
        expect(resolver.resolve(first: first, second: second), isNull);
      },
    );

    test('connected same-layer atoms synthesize tension-driven discovery', () {
      final first = _atom(
        id: 'loneliness',
        label: 'Loneliness',
        category: IdeaCategory.emotion,
      );
      final second = _atom(
        id: 'belonging',
        label: 'Belonging',
        category: IdeaCategory.desire,
      );
      const edge = AtomEdge(
        sourceAtomId: 'loneliness',
        targetAtomId: 'belonging',
        type: AtomRelationType.contrasts,
        directionality: EdgeDirectionality.bidirectional,
        weight: 0.92,
      );

      final result = resolver.resolve(
        first: first,
        second: second,
        connectingEdge: edge,
      );

      expect(result, isNotNull);
      expect(result!.originType, DiscoveryOriginType.synthesized);
      expect(result.pitch, contains('reconciles the creative tension'));
    });

    test('deriveMutation produces child Discovery with Idea DNA lineage', () {
      final human = _atom(
        id: 'creative_block',
        label: 'Creative Block',
        category: IdeaCategory.problem,
      );
      final form = _atom(
        id: 'tabletop_rpg',
        label: 'Tabletop RPG',
        category: IdeaCategory.medium,
      );

      final root = resolver.resolve(
        first: human,
        second: form,
        sourcePackId: 'pack_core_v2',
      )!;
      final mutation = root.mutations.first;
      final child = root.deriveMutation(mutation);

      expect(child.originType, DiscoveryOriginType.mutated);
      expect(child.id, '${root.id}::mut::${mutation.axis.name}');
      expect(child.lineage?.parentDiscoveryId, root.id);
      expect(child.lineage?.mutationAxis, mutation.axis);
      expect(child.lineage?.generation, 2);
      expect(child.lineage?.sourcePackId, 'pack_core_v2');
      expect(child.lineage?.ancestorAtomIds, root.atomIds);
      expect(
        child.mutations.any((m) => m.axis == mutation.axis),
        isFalse,
        reason: 'Applied mutation axis should not repeat on derived child.',
      );
    });

    test(
      'exhaustive 3,160-pair core v2 matrix has clean grammar, balanced hit rate, and fast resolution',
      () async {
        final repo = UniverseRepositoryImpl();
        final pack = await repo.loadDefaultPack();
        final atoms = pack.atoms;
        final totalPairs = atoms.length * (atoms.length - 1) ~/ 2;
        expect(totalPairs, 3160);

        final stopwatch = Stopwatch()..start();
        var curatedCount = 0;
        var synthesizedCount = 0;
        var bounceCount = 0;
        final seenIds = <String>{};

        for (var i = 0; i < atoms.length; i++) {
          for (var j = i + 1; j < atoms.length; j++) {
            final result = repo.findDiscovery(atoms[i].id, atoms[j].id);
            if (result == null) {
              bounceCount++;
              continue;
            }
            expect(seenIds.add(result.id), isTrue);
            expect(result.title.trim(), isNotEmpty);
            expect(result.pitch.trim(), isNotEmpty);
            expect(result.whyItWorks.trim(), isNotEmpty);
            expect(result.title.contains('  '), isFalse);
            expect(result.pitch.contains('  '), isFalse);
            expect(result.whyItWorks.contains('  '), isFalse);
            expect(result.pitch.contains('..'), isFalse);
            expect(result.whyItWorks.contains('..'), isFalse);
            expect(result.title.contains('+'), isFalse);
            expect(result.noveltyScore, inInclusiveRange(0.0, 1.0));
            expect(result.feasibilityScore, inInclusiveRange(0.0, 1.0));
            expect(result.mutations, hasLength(3));

            if (result.originType == DiscoveryOriginType.curated) {
              curatedCount++;
            } else {
              synthesizedCount++;
            }
          }
        }
        stopwatch.stop();

        expect(curatedCount, 50);
        expect(curatedCount + synthesizedCount + bounceCount, totalPairs);
        final hitRate = (curatedCount + synthesizedCount) / totalPairs;
        expect(hitRate, inInclusiveRange(0.65, 0.90));
        expect(bounceCount, greaterThan(300));
        expect(
          stopwatch.elapsedMilliseconds,
          lessThan(1000),
          reason: 'All 3,160 pair resolutions should complete well under 1s.',
        );
      },
    );
  });
}
