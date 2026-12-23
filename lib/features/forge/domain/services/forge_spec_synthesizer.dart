import '../../../../core/l10n/sky_strings.dart';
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
    bool isKorean = false,
  }) {
    if (isKorean) {
      return _synthesizeKorean(
        discovery: discovery,
        seedAtomLabels: seedAtomLabels,
        mode: mode,
        lineageChain: lineageChain,
      );
    }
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

  ForgeSpec _synthesizeKorean({
    required Discovery discovery,
    required List<String> seedAtomLabels,
    required ForgeBuildMode mode,
    required List<DiscoveryLineage> lineageChain,
  }) {
    final generation = discovery.lineage?.generation ?? 1;
    final targetForm = discovery.possibleForms.isNotEmpty
        ? discovery.possibleForms.first
        : switch (mode) {
            ForgeBuildMode.weekendPrototype => '인터랙티브 마이크로 프로토타입',
            ForgeBuildMode.soloApp => '1인 집중 모바일 앱',
            ForgeBuildMode.physicalArtifact => '촉각 물리 오브제',
            ForgeBuildMode.communityExperiment => '소규모 창작 리추얼',
          };
    final seedDisplay = seedAtomLabels.isNotEmpty
        ? seedAtomLabels
        : discovery.atomIds
              .map((id) => id.replaceAll('_', ' '))
              .toList(growable: false);
    final highRisk = discovery.feasibilityScore < 0.72;
    final axis =
        discovery.lineage?.mutationAxis ??
        (lineageChain.isNotEmpty ? lineageChain.last.mutationAxis : null);
    final mutationNote = switch (axis) {
      null => null,
      MutationAxis.smaller =>
        '"더 작게" 변이 원칙 유지: 전체 경험을 30초 안에 끝나는 단 하나의 제스처로 응축합니다.',
      MutationAxis.game =>
        '"게임화" 변이 원칙 유지: 명확한 촉각 규칙과 즐거운 긴장감, 즉시 재도전 루프를 설계합니다.',
      MutationAxis.stranger =>
        '"기묘하게" 변이 원칙 유지: 낯설고 독특한 핵심 디테일을 평범하게 깎아내지 말고 전면에 세웁니다.',
      MutationAxis.withoutAi =>
        '"AI 없이" 변이 원칙 유지: 100% 결정론적 규칙과 오프라인 손맛으로만 완결합니다.',
      MutationAxis.soloBuildable =>
        '"주말 1인 제작" 원칙 유지: 한 사람이 일주일 내 유지보수할 수 있는 최소 구조만 채택합니다.',
      MutationAxis.physical => '"물리적 오브제" 원칙 유지: 실제 공간과 손끝의 질감에 경험의 중심을 둡니다.',
      MutationAxis.social => '"소규모 공유" 원칙 유지: 공개 피드 대신 2~6명의 친밀한 서클에 맞춰 설계합니다.',
    };

    final oneLine =
        '${discovery.title} — $targetForm 형태: ${discovery.pitch.trim()}';

    final validationQuestion = switch (mode) {
      ForgeBuildMode.weekendPrototype =>
        '프로토타입을 만진 지 60초 안에, 별도 설명 없이도 "${discovery.title}"의 핵심 재미를 바로 느낄까?',
      ForgeBuildMode.soloApp =>
        '초기 테스터 5명이 알림 없이도 3일째 스스로 다시 열어볼 만큼 일상의 틈에 자연스럽게 맞을까?',
      ForgeBuildMode.physicalArtifact =>
        '"${discovery.title}"의 거친 목업 하나를 책상이나 방에 두었을 때 공간의 분위기가 즉시 달라질까?',
      ForgeBuildMode.communityExperiment =>
        '8~12명의 참여자가 첫 라운드를 완주하고 자발적으로 친구 한 명을 초대할까?',
    };

    final mvpScope = <String>[
      '"$targetForm" 하나의 핵심 경험에만 집중: ${discovery.pitch.trim()}',
      if (seedDisplay.length >= 2)
        '첫 화면과 첫 터치에서 ${KoJosa.and(seedDisplay[0])} ${seedDisplay[1]}의 결합 매력이 바로 체감되도록 설계.'
      else
        '복잡한 온보딩 벽 없이 앱을 열자마자 대표 인터랙션이 즉시 작동하도록 구현.',
      ?mutationNote,
      if (highRisk)
        '비주얼을 다듬기 전에 가장 까다로운 기술·경험 불확실성을 2시간짜리 프로토타입으로 먼저 검증.'
      else
        '완전 오프라인에서도 100ms 이내로 반응하는 로컬 우선 상태로 경쾌한 손맛 확보.',
      switch (mode) {
        ForgeBuildMode.weekendPrototype =>
          '공유 가능한 단일 링크나 TestFlight 빌드로 배포하고 마지막에 한 줄 피드백만 수집.',
        ForgeBuildMode.soloApp => '최소한의 로컬 저장, 깔끔한 빈 상태/에러 처리, 원탭 공유 기능까지만 완성.',
        ForgeBuildMode.physicalArtifact =>
          '종이·폼·기성 LED/사운드로 거친 물리 시제품 3종을 만들고 실제 공간에서 촬영 검증.',
        ForgeBuildMode.communityExperiment =>
          '백엔드 자동화 전에 72시간 한정 파일럿 기수를 가벼운 수동 큐레이션으로 먼저 운영.',
      },
    ];

    final nonGoals = <String>[
      'v1에서는 필수 회원가입, 로그인 장벽, 소셜 피드 전부 제외.',
      '복잡한 설정 화면, 대시보드, 다단계 결제 화면 금지.',
      switch (mode) {
        ForgeBuildMode.weekendPrototype =>
          '커스텀 백엔드와 클라우드 동기화 제외 — 로컬 시드 데이터로 완결.',
        ForgeBuildMode.soloApp => '모바일 핵심 루프 리텐션 검증 전까지 데스크톱·워치 확장 보류.',
        ForgeBuildMode.physicalArtifact =>
          '인체공학과 감각 검증 전까지 커스텀 PCB·금형·양산 견적 금지.',
        ForgeBuildMode.communityExperiment =>
          '1기 성공 전까지 자동 모더레이션, 공개 디렉토리, 그로스 루프 금지.',
      },
      if (discovery.noveltyScore >= 0.8) '독특한 개성을 평범한 생산성 체크리스트로 희석하지 않기.',
    ];

    final milestones = [
      ForgeMilestone(
        dayLabel: 'Day 1',
        headline: highRisk ? '핵심 감각 리스크 선검증' : '플레이 가능한 핵심 슬라이스',
        deliverable: highRisk
            ? '"${discovery.title}"의 핵심 메커닉이 실제로 매력적인지 2~4시간 집중 실험으로 확인.'
            : '군더더기 UI를 빼고 실제 콘텐츠가 돌아가는 "$targetForm" 수직 슬라이스 완성.',
      ),
      const ForgeMilestone(
        dayLabel: 'Day 3',
        headline: '촉각 폴리싱 & 3인 무설명 테스트',
        deliverable: '리듬·타이포·피드백을 다듬고 3명에게 설명 없이 건네어 눈이 반짝이는 순간을 관찰.',
      ),
      ForgeMilestone(
        dayLabel: 'Day 7',
        headline: mode == ForgeBuildMode.weekendPrototype
            ? '결정: 유지, 변주, 또는 v1 공개'
            : 'v1 배포 & 실사용자 시그널 점검',
        deliverable: '작은 실제 그룹에 v1을 공개하고 정성 반응을 기록해 고도화 여부를 결정.',
      ),
    ];

    final architecture = switch (mode) {
      ForgeBuildMode.weekendPrototype => const <String>[
        '로컬 시드 데이터로 즉시 구동되는 단일 화면 인터랙티브 캔버스.',
        '인터랙션 상태와 렌더링을 분리한 얇은 컨트롤러 1개.',
        '실사용자 3명 대상 1분 사용성 테스트 시나리오.',
      ],
      ForgeBuildMode.soloApp => <String>[
        '무로그인 부팅 + 로컬 영구 저장 기반 Flutter/Next.js 클라이언트.',
        '"${discovery.title}" 핵심 규칙을 단위 테스트와 함께 캡슐화한 도메인 서비스.',
        '핵심 경험을 막지 않는 선택적 콘텐츠 갱신/공유 API.',
      ],
      ForgeBuildMode.physicalArtifact => const <String>[
        '크기·무게·시선을 검증하는 종이/카드보드 형태 목업.',
        '빛·소리·진동 반응을 시뮬레이션하는 스마트폰 또는 기성 마이크로컨트롤러.',
        '자연광과 저녁 조명에서 촬영한 20초 데모 클립.',
      ],
      ForgeBuildMode.communityExperiment => const <String>[
        '72시간 소규모 파일럿 운영(단톡방, 공유 문서, 또는 미니 웹 드롭).',
        '명확한 시작·마감 의식과 정원 제한이 있는 일일 리듬.',
        '소프트웨어 개발 필요 여부를 판단하기 위한 종료 인터뷰 기록.',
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
}
