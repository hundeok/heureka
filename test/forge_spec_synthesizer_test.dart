import 'package:flutter_test/flutter_test.dart';
import 'package:heureka/features/forge/domain/entities/forge_spec.dart';
import 'package:heureka/features/forge/domain/services/forge_spec_synthesizer.dart';
import 'package:heureka/features/universe/domain/entities/discovery.dart';
import 'package:heureka/features/universe/domain/entities/discovery_lineage.dart';

void main() {
  const synthesizer = ForgeSpecSynthesizer();

  const discovery = Discovery(
    id: 'disc_v2_org::mut::smaller',
    atomIds: ['ambient_computing', 'bioluminescence'],
    title: 'Desk Tide Vial',
    pitch:
        'A palm-sized glass desk vessel whose calm glow tracks deep focus windows without notifications.',
    whyItWorks:
        'Peripheral optical cues preserve flow far better than buzzing screens.',
    tags: ['calm', 'light', 'focus'],
    possibleForms: ['Desktop Glass Object', 'Companion Widget'],
    noveltyScore: 0.88,
    feasibilityScore: 0.68,
    originType: DiscoveryOriginType.mutated,
    lineage: DiscoveryLineage(
      parentDiscoveryId: 'disc_v2_org',
      originType: DiscoveryOriginType.mutated,
      mutationAxis: MutationAxis.smaller,
      generation: 2,
      ancestorAtomIds: ['ambient_computing', 'bioluminescence'],
    ),
  );

  group('ForgeSpecSynthesizer', () {
    test(
      'synthesizes tailored, deterministic build specs across all 4 ForgeBuildModes',
      () {
        for (final mode in ForgeBuildMode.values) {
          final spec1 = synthesizer.synthesize(
            discovery: discovery,
            seedAtomLabels: const ['Ambient Computing', 'Bioluminescence'],
            mode: mode,
          );
          final spec2 = synthesizer.synthesize(
            discovery: discovery,
            seedAtomLabels: const ['Ambient Computing', 'Bioluminescence'],
            mode: mode,
          );

          expect(spec1, spec2);
          expect(spec1.title, 'Desk Tide Vial');
          expect(spec1.generation, 2);
          expect(spec1.targetForm, 'Desktop Glass Object');
          expect(spec1.mvpScope.length, greaterThanOrEqualTo(4));
          expect(spec1.explicitNonGoals.length, greaterThanOrEqualTo(3));
          expect(spec1.milestones, hasLength(3));
          expect(spec1.architectureSketch, hasLength(3));
          // High-risk feasibility (<0.72) triggers Day 1 de-risking spike
          expect(spec1.milestones.first.headline, contains('De-risk'));
          // Preserves MutationAxis.smaller guidance
          expect(
            spec1.mvpScope.any((line) => line.contains('Smaller')),
            isTrue,
          );

          final markdown = spec1.toMarkdownHandoff();
          expect(markdown, contains('# Build Spec: Desk Tide Vial'));
          expect(
            markdown,
            contains('Idea DNA: Gen 2 · Ambient Computing × Bioluminescence'),
          );
          expect(markdown, contains('## 4. MVP Scope'));
          expect(markdown, contains('## 5. Explicit Non-Goals'));
          expect(markdown, contains('## 6. Execution Plan'));
          expect(markdown, contains('## 8. Agent Handoff Instructions'));
        }
      },
    );
  });
}
