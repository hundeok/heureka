import '../../../universe/domain/entities/discovery.dart';
import '../../../universe/domain/entities/discovery_lineage.dart';
import '../entities/forge_spec.dart';

/// Pure, deterministic synthesizer that crystallizes any saved [Discovery]
/// into an actionable Blueprint §16–§18 [ForgeSpec] with zero network latency.
class ForgeSpecSynthesizer {
  const ForgeSpecSynthesizer();

  ForgeSpec synthesize({
    required Discovery discovery,
    required List<String> seedAtomLabels,
    required ForgeBuildMode mode,
    List<DiscoveryLineage> lineageChain = const [],
  }) {
    final generation = discovery.lineage?.generation ?? 1;
    final targetForm = _chooseTargetForm(discovery, mode);
    final seedDisplay = seedAtomLabels.isNotEmpty
        ? seedAtomLabels
        : discovery.atomIds
              .map((id) => id.replaceAll('_', ' '))
              .toList(growable: false);
    final highRisk = discovery.feasibilityScore < 0.72;
    final mutationNote = _mutationGuidance(discovery, lineageChain);

    final oneLine =
        '${discovery.title} is a $targetForm: ${discovery.pitch.trim()}';

    final validationQuestion = switch (mode) {
      ForgeBuildMode.weekendPrototype =>
        'Within 60 seconds of touching the prototype, do people feel the core delight of "${discovery.title}" without explanation?',
      ForgeBuildMode.soloApp =>
        'Will 5 early testers return unprompted on Day 3 because "$targetForm" genuinely fits a real daily moment?',
      ForgeBuildMode.physicalArtifact =>
        'Does holding or placing a rough physical mockup of "${discovery.title}" change the mood of the room immediately?',
      ForgeBuildMode.communityExperiment =>
        'Do 8–12 participants complete one full round of "${discovery.title}" and voluntarily invite one friend?',
    };

    final mvpScope = <String>[
      'Build one focused "$targetForm" centered strictly on: ${discovery.pitch.trim()}',
      if (seedDisplay.length >= 2)
        'Make the tension between ${seedDisplay[0]} and ${seedDisplay[1]} directly tangible on the first screen or first interaction.'
      else
        'Surface the signature interaction immediately on launch with zero onboarding wall.',
      ?mutationNote,
      if (highRisk)
        'De-risk the hardest technical or experiential unknown first with a disposable 2-hour spike before polishing visuals.'
      else
        'Keep local-first state so the core loop feels instantaneous (<100ms response) even completely offline.',
      switch (mode) {
        ForgeBuildMode.weekendPrototype =>
          'Ship a single shareable link or TestFlight build with one feedback prompt at the end.',
        ForgeBuildMode.soloApp =>
          'Include minimal local persistence, clean empty/error states, and one crisp share or export gesture.',
        ForgeBuildMode.physicalArtifact =>
          'Fabricate 3 rough physical iterations (paper, foam, or off-the-shelf LEDs/audio) and photograph them in real environments.',
        ForgeBuildMode.communityExperiment =>
          'Run one time-boxed 72-hour cohort using lightweight async prompts and manual curation before writing backend automation.',
      },
    ];

    final nonGoals = <String>[
      'No mandatory account creation, login wall, or social feed in v1.',
      'No settings overload, analytics dashboards, or multi-tier pricing screens.',
      switch (mode) {
        ForgeBuildMode.weekendPrototype =>
          'No custom backend or cloud sync — use hardcoded or local seed fixtures.',
        ForgeBuildMode.soloApp =>
          'No cross-platform desktop/watch expansion until the primary mobile/web core loop retains testers.',
        ForgeBuildMode.physicalArtifact =>
          'No custom PCB, injection molding, or manufacturing quotes until ergonomics are proven.',
        ForgeBuildMode.communityExperiment =>
          'No automated moderation, public discovery directory, or growth loops before Cohort 1 succeeds.',
      },
      if (discovery.noveltyScore >= 0.8)
        'Avoid watering down the signature strangeness into a generic productivity checklist.',
    ];

    final milestones = _buildMilestones(
      discovery: discovery,
      targetForm: targetForm,
      mode: mode,
      highRisk: highRisk,
    );

    final architecture = switch (mode) {
      ForgeBuildMode.weekendPrototype => <String>[
        'Single-screen interactive canvas or micro-web prototype with deterministic local seed data.',
        'One clean state controller separating interaction feel from presentation.',
        'Instrumented 1-minute usability test script with 3 real people.',
      ],
      ForgeBuildMode.soloApp => <String>[
        'Local-first client (Flutter or Next.js) with zero-login boot and persistent local storage.',
        'Thin domain service encapsulating the core "${discovery.title}" mechanic with unit tests.',
        'Optional edge API only for content refreshes or export — never blocking core interaction.',
      ],
      ForgeBuildMode.physicalArtifact => <String>[
        'Cardboard/paper form-factor study testing scale, weight, and sightlines.',
        'Companion phone screen or off-the-shelf microcontroller simulating light/sound/haptic behavior.',
        'Short 20-second demo reel showing the artifact in natural daylight/evening context.',
      ],
      ForgeBuildMode.communityExperiment => <String>[
        'Concierge-operated 72-hour pilot (group chat, shared doc, or tiny web drop).',
        'Structured daily cadence with explicit start/end ritual and clear participant cap.',
        'Post-pilot debrief capturing verbatim quotes to decide whether software is even needed.',
      ],
    };

    return ForgeSpec(
      discoveryId: discovery.id,
      title: discovery.title,
      mode: mode,
      generation: generation,
      seedAtoms: List<String>.unmodifiable(seedDisplay),
      targetForm: targetForm,
      oneLineDefinition: oneLine,
      whyItWorks: discovery.whyItWorks,
      firstValidationQuestion: validationQuestion,
      mvpScope: List<String>.unmodifiable(mvpScope),
      explicitNonGoals: List<String>.unmodifiable(nonGoals),
      milestones: List<ForgeMilestone>.unmodifiable(milestones),
      architectureSketch: List<String>.unmodifiable(architecture),
      tags: List<String>.unmodifiable(discovery.tags),
      noveltyScore: discovery.noveltyScore,
      feasibilityScore: discovery.feasibilityScore,
    );
  }

  String _chooseTargetForm(Discovery discovery, ForgeBuildMode mode) {
    if (discovery.possibleForms.isNotEmpty) {
      return discovery.possibleForms.first;
    }
    return switch (mode) {
      ForgeBuildMode.weekendPrototype => 'interactive micro-prototype',
      ForgeBuildMode.soloApp => 'focused solo mobile app',
      ForgeBuildMode.physicalArtifact => 'tactile physical object',
      ForgeBuildMode.communityExperiment => 'small-group creative ritual',
    };
  }

  String? _mutationGuidance(
    Discovery discovery,
    List<DiscoveryLineage> lineageChain,
  ) {
    final axis =
        discovery.lineage?.mutationAxis ??
        (lineageChain.isNotEmpty ? lineageChain.last.mutationAxis : null);
    if (axis == null) return null;
    return switch (axis) {
      MutationAxis.smaller =>
        'Honor the "Smaller" mutation: constrain the entire experience to a single micro-interaction under 30 seconds.',
      MutationAxis.game =>
        'Honor the "Game" mutation: give clear tactile rules, playful tension, and an immediate replay loop.',
      MutationAxis.stranger =>
        'Honor the "Stranger" mutation: lean into the uncanny focal detail rather than smoothing it away.',
      MutationAxis.withoutAi =>
        'Honor the "Without AI" mutation: keep 100% deterministic, human-authored or local algorithmic craft.',
      MutationAxis.soloBuildable =>
        'Honor the "Solo-Buildable" mutation: keep every component maintainable by one creator in under a week.',
      MutationAxis.physical =>
        'Honor the "Physical" mutation: anchor the experience to a tangible surface, object, or real-world space.',
      MutationAxis.social =>
        'Honor the "Social" mutation: design for intimate 2–6 person co-presence rather than broadcast feeds.',
    };
  }

  List<ForgeMilestone> _buildMilestones({
    required Discovery discovery,
    required String targetForm,
    required ForgeBuildMode mode,
    required bool highRisk,
  }) {
    return [
      ForgeMilestone(
        dayLabel: 'Day 1',
        headline: highRisk ? 'De-risk the Core Spark' : 'Playable Core Slice',
        deliverable: highRisk
            ? 'Run a focused technical/experiential spike proving the core mechanic of "${discovery.title}" actually feels magical.'
            : 'Build the stripped-down "$targetForm" vertical slice with real content and zero chrome.',
      ),
      const ForgeMilestone(
        dayLabel: 'Day 3',
        headline: 'Tactile Polish & 3-Person Test',
        deliverable:
            'Tighten pacing, typography, and feedback; put it in front of 3 real people silently and watch where their eyes light up.',
      ),
      ForgeMilestone(
        dayLabel: 'Day 7',
        headline: mode == ForgeBuildMode.weekendPrototype
            ? 'Decide: Keep, Mutate, or Ship v1'
            : 'Shippable v1 & Signal Check',
        deliverable:
            'Publish a clean v1 to a small real audience, log qualitative reactions, and decide whether to evolve or double down.',
      ),
    ];
  }
}
