import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heureka/core/database/app_database.dart' hide DiscoveryLineage;
import 'package:heureka/core/preferences/app_preferences_repository.dart';
import 'package:heureka/features/constellation/data/repositories/constellation_repository_impl.dart';
import 'package:heureka/features/constellation/presentation/layout/constellation_map_layout.dart';
import 'package:heureka/features/universe/domain/entities/discovery.dart';
import 'package:heureka/features/universe/domain/entities/discovery_lineage.dart';
import 'package:heureka/features/universe/domain/entities/idea_atom.dart';
import 'package:heureka/features/universe/domain/services/taste_profile_tracker.dart';

IdeaAtom _atom(
  String id,
  IdeaCategory category, {
  List<String> tags = const [],
  double novelty = 0.5,
}) {
  return IdeaAtom(
    id: id,
    label: id,
    summary: 'Summary for $id.',
    category: category,
    sourceName: 'Test',
    tags: tags,
    relatedAtomIds: const [],
    rarity: AtomRarity.common,
    novelty: novelty,
  );
}

Discovery _discovery(
  String id, {
  required String title,
  required List<String> atomIds,
  List<String> tags = const [],
  DiscoveryLineage? lineage,
}) {
  return Discovery(
    id: id,
    atomIds: atomIds,
    title: title,
    pitch: 'Pitch for $title.',
    whyItWorks: 'Why $title works.',
    tags: tags,
    possibleForms: const ['App'],
    noveltyScore: 0.78,
    feasibilityScore: 0.84,
    originType: lineage?.originType ?? DiscoveryOriginType.curated,
    lineage: lineage,
  );
}

void main() {
  group('Persistent TasteSnapshot & SkyMood', () {
    test(
      'serializes, persists through Drift AppPreferences, and restores identical taste weights and mood',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final prefs = DriftAppPreferencesRepository(db);

        final tracker = UserTasteTracker();
        final techAtom = _atom(
          'ambient',
          IdeaCategory.technology,
          tags: ['calm', 'sensor'],
        );
        final worldAtom = _atom(
          'nocturne',
          IdeaCategory.worldview,
          tags: ['night', 'craft'],
        );
        final dismissed = _atom('noise', IdeaCategory.problem, tags: ['city']);

        tracker
          ..recordTap(techAtom)
          ..recordCollision(techAtom, worldAtom)
          ..recordFlick(dismissed)
          ..setMood(SkyMood.quiet);

        final snapshot = tracker.toSnapshot();
        await prefs.saveTasteSnapshotJson(snapshot.toJsonString());
        final raw = await prefs.getTasteSnapshotJson();

        final restoredTracker = UserTasteTracker()
          ..hydrateFrom(TasteSnapshot.fromJsonString(raw));

        expect(restoredTracker.signalCount, tracker.signalCount);
        expect(restoredTracker.activeMood, SkyMood.quiet);
        expect(
          restoredTracker.dominantCategories(limit: 2),
          contains(IdeaCategory.technology),
        );
        expect(
          restoredTracker.affinityScore(techAtom),
          greaterThan(restoredTracker.affinityScore(dismissed)),
        );

        restoredTracker.reset(keepMood: false);
        expect(restoredTracker.signalCount, 0);
        expect(restoredTracker.activeMood, SkyMood.open);
        expect(restoredTracker.dominantCategories(), isEmpty);
      },
    );

    test(
      'SkyMood biases cloud selection gently without requiring prior signals',
      () {
        final pool = [
          _atom('tech_1', IdeaCategory.technology, novelty: 0.4),
          _atom('tech_2', IdeaCategory.technology, novelty: 0.45),
          _atom('mech_1', IdeaCategory.mechanism),
          _atom('quiet_1', IdeaCategory.emotion, tags: ['calm', 'memory']),
          _atom(
            'quiet_2',
            IdeaCategory.visualMotif,
            tags: ['craft', 'analog'],
            novelty: 0.52,
          ),
          _atom(
            'weird_1',
            IdeaCategory.constraint,
            tags: ['surreal'],
            novelty: 0.95,
          ),
        ];

        final quietTracker = UserTasteTracker()..setMood(SkyMood.quiet);
        final quietSelection = quietTracker.selectBalanced(
          pool,
          count: 3,
          seed: 7,
        );
        expect(
          quietSelection.map((a) => a.id),
          containsAll(['quiet_1', 'quiet_2']),
        );

        final inventiveTracker = UserTasteTracker()..setMood(SkyMood.inventive);
        final inventiveSelection = inventiveTracker.selectBalanced(
          pool,
          count: 3,
          seed: 7,
        );
        expect(
          inventiveSelection
              .where((a) => const {'mech_1', 'tech_1', 'tech_2'}.contains(a.id))
              .length,
          greaterThanOrEqualTo(2),
        );
      },
    );
  });

  group('Multi-Generation Idea DNA Family & Spatial Constellation Map', () {
    test(
      'getLineageFamily gathers root, sibling branches, and grandchildren ordered by generation',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = ConstellationRepositoryImpl(db);

        final root = _discovery(
          'root_1',
          title: 'Organic Displays',
          atomIds: ['ambient_computing', 'bioluminescence'],
          lineage: const DiscoveryLineage(
            originType: DiscoveryOriginType.curated,
            ancestorAtomIds: ['ambient_computing', 'bioluminescence'],
          ),
        );
        final childA = _discovery(
          'root_1::mut::smaller',
          title: 'Desk Tide Vial',
          atomIds: ['ambient_computing', 'bioluminescence'],
          lineage: const DiscoveryLineage(
            parentDiscoveryId: 'root_1',
            originType: DiscoveryOriginType.mutated,
            mutationAxis: MutationAxis.smaller,
            generation: 2,
            ancestorAtomIds: ['ambient_computing', 'bioluminescence'],
          ),
        );
        final childB = _discovery(
          'root_1::mut::game',
          title: 'Reef Pulse Toy',
          atomIds: ['ambient_computing', 'bioluminescence'],
          lineage: const DiscoveryLineage(
            parentDiscoveryId: 'root_1',
            originType: DiscoveryOriginType.mutated,
            mutationAxis: MutationAxis.game,
            generation: 2,
            ancestorAtomIds: ['ambient_computing', 'bioluminescence'],
          ),
        );
        final grandChild = _discovery(
          'root_1::mut::smaller::gen3',
          title: 'Pocket Tide Beacon',
          atomIds: ['ambient_computing', 'bioluminescence', 'deep_sea_ecology'],
          lineage: const DiscoveryLineage(
            parentDiscoveryId: 'root_1::mut::smaller',
            originType: DiscoveryOriginType.synthesized,
            generation: 3,
            ancestorAtomIds: [
              'ambient_computing',
              'bioluminescence',
              'deep_sea_ecology',
            ],
          ),
        );
        final unrelated = _discovery(
          'other_1',
          title: 'Unrelated Idea',
          atomIds: ['auction', 'loneliness'],
        );

        for (final d in [root, childA, childB, grandChild, unrelated]) {
          await repo.saveDiscovery(d);
        }

        // Querying from any branch (even Gen 3 grandchild) retrieves the entire 4-node family.
        final family = await repo.getLineageFamily(grandChild.id);
        expect(family.map((d) => d.id), [
          'root_1',
          'root_1::mut::game',
          'root_1::mut::smaller',
          'root_1::mut::smaller::gen3',
        ]);
      },
    );

    test(
      'ConstellationMapLayout computes deterministic, in-bounds stars with lineage & kinship links and hit-testing',
      () {
        final items = [
          _discovery(
            'd1',
            title: 'Root Spark',
            atomIds: ['loneliness', 'bioluminescence'],
            tags: ['calm', 'light'],
            lineage: const DiscoveryLineage(
              originType: DiscoveryOriginType.curated,
            ),
          ),
          _discovery(
            'd2',
            title: 'Evolved Spark',
            atomIds: ['loneliness', 'bioluminescence'],
            tags: ['calm', 'light'],
            lineage: const DiscoveryLineage(
              parentDiscoveryId: 'd1',
              originType: DiscoveryOriginType.mutated,
              mutationAxis: MutationAxis.smaller,
              generation: 2,
            ),
          ),
          _discovery(
            'd3',
            title: 'Kinship Spark',
            atomIds: ['loneliness', 'spatial_audio'],
            tags: ['calm', 'audio'],
          ),
          _discovery(
            'd4',
            title: 'Distant Star',
            atomIds: ['auction', 'territory_capture'],
            tags: ['market', 'strategy'],
          ),
        ];

        final layout1 = ConstellationMapLayout.compute(items);
        final layout2 = ConstellationMapLayout.compute(items);

        expect(layout1.nodes, hasLength(4));
        for (var i = 0; i < layout1.nodes.length; i++) {
          expect(layout1.nodes[i].position, layout2.nodes[i].position);
          expect(
            layout1.nodes[i].position.dx,
            inInclusiveRange(60, layout1.canvasSize.width - 60),
          );
          expect(
            layout1.nodes[i].position.dy,
            inInclusiveRange(60, layout1.canvasSize.height - 60),
          );
        }

        expect(
          layout1.links.where((l) => l.kind == ConstellationLinkKind.lineage),
          hasLength(1),
        );
        expect(
          layout1.links.where((l) => l.kind == ConstellationLinkKind.kinship),
          isNotEmpty,
        );

        final hit = layout1.hitTest(layout1.nodes[1].position);
        expect(hit?.discovery.id, 'd2');
      },
    );
  });
}
