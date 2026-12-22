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
  String toMarkdownHandoff({bool isKorean = false}) {
    if (isKorean) {
      final modeKo = switch (mode) {
        ForgeBuildMode.weekendPrototype => '주말 프로토타입 · 1–3일',
        ForgeBuildMode.soloApp => '1인 앱 · 7일',
        ForgeBuildMode.physicalArtifact => '촉각 오브제 · 3–7일',
        ForgeBuildMode.communityExperiment => '소규모 실험 · 3–5일',
      };
      final buffer = StringBuffer()
        ..writeln('# 빌드 스펙: $title')
        ..writeln()
        ..writeln('> HEUREKA Forge 생성 (`$modeKo`)')
        ..writeln(
          '> 아이디어 DNA: Gen $generation · ${seedAtoms.isEmpty ? "오리지널 영감" : seedAtoms.join(" × ")}',
        )
        ..writeln(
          '> 지표: 참신함 ${(noveltyScore * 100).round()}% · 실현성 ${(feasibilityScore * 100).round()}% · 목표 형태: $targetForm',
        )
        ..writeln()
        ..writeln('## 1. 한 줄 정의')
        ..writeln(oneLineDefinition)
        ..writeln()
        ..writeln('## 2. 왜 통하는가')
        ..writeln(whyItWorks)
        ..writeln()
        ..writeln('## 3. 핵심 검증 질문')
        ..writeln(firstValidationQuestion)
        ..writeln()
        ..writeln('## 4. MVP 핵심 범위 (딱 여기까지만 구현)')
        ..writeln(mvpScope.map((item) => '- [ ] $item').join('\n'))
        ..writeln()
        ..writeln('## 5. 과감히 버릴 것 (비목표)')
        ..writeln(explicitNonGoals.map((item) => '- $item').join('\n'))
        ..writeln()
        ..writeln('## 6. 실행 로드맵 (Day 1 / Day 3 / Day 7)');

      for (final m in milestones) {
        buffer.writeln('- **${m.dayLabel} — ${m.headline}**: ${m.deliverable}');
      }

      buffer
        ..writeln()
        ..writeln('## 7. 가벼운 아키텍처 스케치')
        ..writeln(architectureSketch.map((step) => '- $step').join('\n'))
        ..writeln()
        ..writeln('## 8. AI 에이전트 핸드오프 지침')
        ..writeln(
          '불필요한 의존성 없이 Day 1 수직 슬라이스부터 먼저 구현하고, 정적 분석 0 경고와 핵심 E2E 테스트 통과를 확인한 뒤 확장하세요.',
        );

      return buffer.toString().trimRight();
    }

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
