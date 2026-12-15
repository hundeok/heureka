import 'package:equatable/equatable.dart';

enum ForgeBuildMode {
  weekendPrototype(
    label: 'Weekend Prototype',
    horizon: '1–3 days',
    summary: 'Smallest testable artifact to prove the core feeling fast.',
  ),
  soloApp(
    label: 'Solo App',
    horizon: '7 days',
    summary: 'Clean, shippable single-creator mobile or web v1.',
  ),
  physicalArtifact(
    label: 'Tactile Study',
    horizon: '3–7 days',
    summary: 'Physical object, print zine, or ambient hardware mock.',
  ),
  communityExperiment(
    label: 'Micro Ritual',
    horizon: '3–5 days',
    summary: 'Lightweight shared ritual for 5–20 real participants.',
  );

  const ForgeBuildMode({
    required this.label,
    required this.horizon,
    required this.summary,
  });

  final String label;
  final String horizon;
  final String summary;
}

class ForgeMilestone extends Equatable {
  const ForgeMilestone({
    required this.dayLabel,
    required this.headline,
    required this.deliverable,
  });

  final String dayLabel;
  final String headline;
  final String deliverable;

  @override
  List<Object?> get props => [dayLabel, headline, deliverable];
}

class ForgeSpec extends Equatable {
  const ForgeSpec({
    required this.discoveryId,
    required this.title,
    required this.mode,
    required this.generation,
    required this.seedAtoms,
    required this.targetForm,
    required this.oneLineDefinition,
    required this.whyItWorks,
    required this.firstValidationQuestion,
    required this.mvpScope,
    required this.explicitNonGoals,
    required this.milestones,
    required this.architectureSketch,
    required this.tags,
    required this.noveltyScore,
    required this.feasibilityScore,
  });

  final String discoveryId;
  final String title;
  final ForgeBuildMode mode;
  final int generation;
  final List<String> seedAtoms;
  final String targetForm;
  final String oneLineDefinition;
  final String whyItWorks;
  final String firstValidationQuestion;
  final List<String> mvpScope;
  final List<String> explicitNonGoals;
  final List<ForgeMilestone> milestones;
  final List<String> architectureSketch;
  final List<String> tags;
  final double noveltyScore;
  final double feasibilityScore;

  /// Emits a structured, ready-to-paste Master Agent Handoff Markdown document
  /// compatible with Codex, Claude Code, Antigravity, or human collaborators.
  String toMarkdownHandoff() {
    final buffer = StringBuffer()
      ..writeln('# Build Spec: $title')
      ..writeln()
      ..writeln(
        '> Generated from HEUREKA Forge (`${mode.label}` · ${mode.horizon})',
      )
      ..writeln(
        '> Idea DNA: Gen $generation · ${seedAtoms.isEmpty ? "Original Spark" : seedAtoms.join(" × ")}',
      )
      ..writeln(
        '> Scores: Novelty ${(noveltyScore * 100).round()}% · Feasibility ${(feasibilityScore * 100).round()}% · Target Form: $targetForm',
      )
      ..writeln()
      ..writeln('## 1. One-Line Definition')
      ..writeln(oneLineDefinition)
      ..writeln()
      ..writeln('## 2. Why It Holds Together')
      ..writeln(whyItWorks)
      ..writeln()
      ..writeln('## 3. Core Validation Question')
      ..writeln(firstValidationQuestion)
      ..writeln()
      ..writeln('## 4. MVP Scope (Build Strictly This)')
      ..writeln(mvpScope.map((item) => '- [ ] $item').join('\n'))
      ..writeln()
      ..writeln('## 5. Explicit Non-Goals (Cut Ruthlessly)')
      ..writeln(explicitNonGoals.map((item) => '- $item').join('\n'))
      ..writeln()
      ..writeln('## 6. Execution Plan (Day 1 / Day 3 / Day 7)');

    for (final m in milestones) {
      buffer.writeln('- **${m.dayLabel} — ${m.headline}**: ${m.deliverable}');
    }

    buffer
      ..writeln()
      ..writeln('## 7. Lean Architecture Sketch')
      ..writeln(architectureSketch.map((step) => '- $step').join('\n'))
      ..writeln()
      ..writeln('## 8. Agent Handoff Instructions')
      ..writeln(
        'Implement the Day 1 vertical slice first with zero unnecessary dependencies, '
        'strict static analysis, and a passing end-to-end verification test before expanding scope.',
      );

    return buffer.toString().trimRight();
  }

  @override
  List<Object?> get props => [
    discoveryId,
    title,
    mode,
    generation,
    seedAtoms,
    targetForm,
    oneLineDefinition,
    whyItWorks,
    firstValidationQuestion,
    mvpScope,
    explicitNonGoals,
    milestones,
    architectureSketch,
    tags,
    noveltyScore,
    feasibilityScore,
  ];
}
