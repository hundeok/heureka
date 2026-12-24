import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/forge/domain/entities/forge_spec.dart';
import '../../features/universe/data/repositories/universe_sync_service.dart';
import '../../features/universe/domain/entities/discovery.dart';
import '../../features/universe/domain/entities/discovery_lineage.dart';
import '../../features/universe/domain/entities/idea_atom.dart';
import '../../features/universe/domain/services/taste_profile_tracker.dart';
import 'sky_locale.dart';

/// Tiny Hangul final-consonant (받침) particle selector for natural Korean UI copy.
abstract final class KoJosa {
  static bool hasBatchim(String word) {
    final cleaned = word.replaceAll(
      RegExp(r'[\s"“”‘’\x27()\[\]{}<>.,!?·]+$'),
      '',
    );
    if (cleaned.isEmpty) return false;
    final code = cleaned.codeUnitAt(cleaned.length - 1);
    if (code >= 0xAC00 && code <= 0xD7A3) {
      return (code - 0xAC00) % 28 != 0;
    }
    const batchimDigits = {'0', '1', '3', '6', '7', '8'};
    final last = cleaned[cleaned.length - 1].toLowerCase();
    if (batchimDigits.contains(last)) return true;
    const batchimLatin = {'l', 'm', 'n', 'r'};
    return batchimLatin.contains(last);
  }

  static String and(String word) => hasBatchim(word) ? '$word과' : '$word와';
  static String obj(String word) => hasBatchim(word) ? '$word을' : '$word를';
}

final skyStringsProvider = Provider<SkyStrings>((ref) {
  return SkyStrings.of(ref.watch(skyLanguageProvider));
});

/// Strongly-typed bilingual (English & Korean) editorial strings across every
/// HEUREKA screen: Sky, Onboarding, Discovery, Poster Card, Constellation,
/// Star Map, Forge (`MAKE IT`), and Settings.
class SkyStrings {
  const SkyStrings._(this.language);

  final SkyLanguage language;
  bool get ko => language.isKorean;

  static const SkyStrings en = SkyStrings._(SkyLanguage.en);
  static const SkyStrings korean = SkyStrings._(SkyLanguage.ko);

  static SkyStrings of(SkyLanguage language) => language.isKorean ? korean : en;

  // ── Sky ──────────────────────────────────────────────────────────────────
  String get skyTagline =>
      ko ? '생각 하나를 톡. 어떤 세계가 모일까요.' : 'Touch a thought. See what gathers.';
  String get openSettingsTooltip => ko ? '설정 열기' : 'Open settings';
  String get openConstellationTooltip =>
      ko ? '별자리 열기' : 'Open your Constellation';
  String get constellationPill => ko ? '별자리' : 'Constellation';
  String get loadingThoughts => ko ? '생각을 모으는 중' : 'Gathering thoughts';
  String get loadingSemantics =>
      ko ? '하늘에 생각 구름이 떠오르고 있습니다' : 'Ideas are entering the sky';
  String get skyErrorTitle => ko ? '하늘이 잠시 고요해졌어요.' : 'The sky went quiet.';
  String get skyErrorBody => ko
      ? '생각 구름을 불러오지 못했습니다. 다시 열어보세요.'
      : 'We could not gather your thoughts. Try opening the sky again.';
  String get tryAgain => ko ? '다시 시도' : 'Try again';

  String savedSynthesisBanner(String title) => ko
      ? '${KoJosa.obj('"$title"')} 별자리에 저장했어요'
      : 'Saved "$title" to Constellation';
  String releasedAtomBanner(String label) => ko
      ? '${KoJosa.obj('"$label"')} 궤도에서 풀어줬어요'
      : 'Released "$label" from orbit';
  String anchoredAtomBanner(String label) => ko
      ? '${KoJosa.obj('"$label"')} 내 궤도에 고정했어요'
      : 'Anchored "$label" in your orbit';

  // ── Onboarding ───────────────────────────────────────────────────────────
  String get onboardingBeat1 =>
      ko ? '구름을 톡 눌러 관련 생각을 펼쳐보세요' : 'Tap any cloud to blossom thoughts';
  String get onboardingBeat2 => ko
      ? '두 구름을 부딪혀 새로운 아이디어를 깨워보세요'
      : 'Drag two clouds together to spark an idea';
  String get dismissSkyGuide => ko ? '가이드 닫기' : 'Dismiss Sky guide';

  // ── Discovery Sheet ──────────────────────────────────────────────────────
  String originEyebrow(Discovery discovery) {
    final gen = discovery.lineage?.generation ?? 1;
    if (ko) {
      return switch (discovery.originType) {
        DiscoveryOriginType.curated => '새로운 발견',
        DiscoveryOriginType.synthesized => '합성된 영감',
        DiscoveryOriginType.mutated => '변이 · GEN $gen',
      };
    }
    return switch (discovery.originType) {
      DiscoveryOriginType.curated => 'A DISCOVERY EMERGED',
      DiscoveryOriginType.synthesized => 'SYNTHESIZED SPARK',
      DiscoveryOriginType.mutated => 'MUTATION · GEN $gen',
    };
  }

  String get liveSynthesisBadge => ko ? '✦ 라이브 AI' : '✦ Live AI';
  String get liveSynthesisPending => ko ? '다듬는 중…' : 'Refining…';
  String get liveFusionWeaving =>
      ko ? '두 생각의 결을 하나로 엮는 중…' : 'Weaving two thoughts into one…';
  String get noveltyLabel => ko ? '참신함' : 'Novelty';
  String get feasibilityLabel => ko ? '실현성' : 'Feasibility';
  String scoreLabel(double score) {
    if (ko) {
      if (score >= 0.78) return '높음';
      if (score >= 0.48) return '균형';
      return '현실적';
    }
    if (score >= 0.78) return 'High';
    if (score >= 0.48) return 'Medium';
    return 'Grounded';
  }

  String get whyItHoldsTogether =>
      ko ? '이 아이디어가 통하는 이유' : 'WHY IT HOLDS TOGETHER';
  String get mutateThisSpark => ko ? '영감 변주하기' : 'MUTATE THIS SPARK';
  String get possibleForms => ko ? '가능한 형태' : 'POSSIBLE FORMS';
  String get sendToSky => ko ? '하늘로 띄우기' : 'Send to Sky';
  String get saveAction => ko ? '저장' : 'Save';
  String get sharePosterTooltip =>
      ko ? '하늘 포스터 카드 공유' : 'Share Sky Poster Card';
  String get closeTooltip => ko ? '닫기' : 'Close';

  // ── Sky Share Poster Card ────────────────────────────────────────────────
  String get skyPosterCardTitle => ko ? '하늘 포스터 카드' : 'SKY POSTER CARD';
  String get closeShareSheetTooltip => ko ? '공유 시트 닫기' : 'Close share sheet';
  String get sharePosterAction => ko ? '포스터 공유' : 'Share Poster Card';
  String get preparingPoster => ko ? '준비 중…' : 'Preparing…';
  String get copyTextAction => ko ? '텍스트 복사' : 'Copy Text';
  String get copiedLabel => ko ? '복사됨' : 'Copied';
  String get posterReadyMsg =>
      ko ? '포스터 카드가 공유 준비되었습니다.' : 'Poster card ready to share.';
  String get posterFallbackCopiedMsg =>
      ko ? '공유 텍스트를 클립보드에 복사했습니다.' : 'Copied share card text to clipboard.';
  String get shareTextCopiedMsg =>
      ko ? '아이디어 텍스트를 클립보드에 복사했습니다.' : 'Copied share text to clipboard.';
  String get posterFooterTagline => ko ? '생각이 부딪히는 하늘' : 'Where ideas collide';
  String posterEyebrow(Discovery discovery) {
    final gen = discovery.lineage?.generation ?? 1;
    if (ko) {
      return switch (discovery.originType) {
        DiscoveryOriginType.curated => '큐레이션 발견 · GEN $gen',
        DiscoveryOriginType.synthesized => '합성 영감 · GEN $gen',
        DiscoveryOriginType.mutated => '진화한 영감 · GEN $gen',
      };
    }
    return switch (discovery.originType) {
      DiscoveryOriginType.curated => 'CURATED SPARK · GEN $gen',
      DiscoveryOriginType.synthesized => 'SYNTHESIZED · GEN $gen',
      DiscoveryOriginType.mutated => 'EVOLVED IDEA · GEN $gen',
    };
  }

  // ── Constellation ────────────────────────────────────────────────────────
  String get backToSkyTooltip => ko ? '하늘로 돌아가기' : 'Back to the sky';
  String get constellationEyebrow => ko ? 'CONSTELLATION' : 'CONSTELLATION';
  String get constellationHeading =>
      ko ? '다시 꺼내 보고 싶은 아이디어' : 'Ideas worth returning to';
  String get tabDiscoveries => ko ? '발견' : 'Discoveries';
  String get tabStarMap => ko ? '별자리 지도' : 'Star Map';
  String get tabKeptClouds => ko ? '고정한 구름' : 'Kept Clouds';
  String thoughtsCountBadge(int count) => ko ? '생각 $count개' : '$count thoughts';
  String removedDiscoveryBanner(String title) =>
      ko ? '${KoJosa.obj('"$title"')} 삭제했습니다' : 'Removed "$title"';
  String get emptyConstellationTitle =>
      ko ? '아직 하늘이 비어 있어요.' : 'Your sky is still open.';
  String get emptyConstellationBody => ko
      ? '하늘을 거닐며 두 구름을 부딪혀 첫 번째 별자리를 만들어보세요.'
      : 'Explore the sky and collide thoughts to begin your constellation.';
  String get emptyKeptTitle => ko ? '고정한 구름이 없습니다.' : 'No kept clouds yet.';
  String get emptyKeptBody => ko
      ? '하늘의 구름을 길게 누르면 내 궤도에 고정되어 사라지지 않습니다.'
      : 'Press and hold any cloud in the sky to anchor it in your orbit.';
  String get releaseOrbitTooltip => ko ? '궤도에서 해제' : 'Release from orbit';
  String get constellationHiddenError =>
      ko ? '잠시 별자리를 불러오지 못했습니다.' : 'Your constellation is hidden for a moment.';
  String get starMapLegendDna => ko ? '아이디어 DNA' : 'Idea DNA';
  String get starMapLegendShared => ko ? '공유 영감' : 'Shared spark';

  // ── Constellation Detail Sheet ───────────────────────────────────────────
  String detailOriginLabel(DiscoveryOriginType origin) {
    if (ko) {
      return switch (origin) {
        DiscoveryOriginType.curated => '큐레이션 발견',
        DiscoveryOriginType.synthesized => '문법 합성',
        DiscoveryOriginType.mutated => '진화한 변이',
      };
    }
    return switch (origin) {
      DiscoveryOriginType.curated => 'Curated spark',
      DiscoveryOriginType.synthesized => 'Grammar synthesis',
      DiscoveryOriginType.mutated => 'Evolved mutation',
    };
  }

  String get removeFromConstellationTooltip =>
      ko ? '별자리에서 삭제' : 'Remove from Constellation';
  String get ideaDnaHeading => ko ? '아이디어 DNA' : 'IDEA DNA';
  String get tracingLineage => ko ? '계보를 추적하는 중...' : 'Tracing lineage...';
  String get savedBranchesHeading =>
      ko ? '이 계보의 저장된 가지' : 'SAVED BRANCHES IN THIS TREE';
  String get evolveFurtherHeading => ko ? '더 발전시켜 보기' : 'EVOLVE FURTHER';
  String get makeItOpenForge =>
      ko ? '만들어보기 · Forge 열기' : 'Make It · Open Forge';
  String get returnToSkyForCollisions =>
      ko ? '하늘로 띄워 새로운 충돌 만들기' : 'Return to Sky for New Collisions';
  String get lineageRootsPrefix => ko ? '뿌리' : 'Roots';

  // ── Forge (MAKE IT) ──────────────────────────────────────────────────────
  String get backToConstellationTooltip =>
      ko ? '별자리로 돌아가기' : 'Back to Constellation';
  String get forgeEyebrow => ko ? 'FORGE · 만들어보기' : 'FORGE · MAKE IT';
  String get forgeHeading =>
      ko ? '반짝이는 영감을 실행 스펙으로' : 'Turn a spark into a build spec';
  String get forgeBuildShape => ko ? '만들기 형태' : 'BUILD SHAPE';
  String get forgeOneLine => ko ? '한 줄 정의' : 'ONE-LINE DEFINITION';
  String get forgeFirstValidation =>
      ko ? '첫 번째 검증 질문' : 'FIRST VALIDATION QUESTION';
  String get forgeMvpScope =>
      ko ? 'MVP 핵심 범위 (딱 여기까지만)' : 'MVP SCOPE (BUILD STRICTLY THIS)';
  String get forgeNonGoals =>
      ko ? '과감히 버릴 것 (비목표)' : 'EXPLICIT NON-GOALS (CUT RUTHLESSLY)';
  String get forgePlan => ko ? '1 / 3 / 7일 실행 로드맵' : '1 / 3 / 7-DAY PLAN';
  String get forgeHandoff =>
      ko ? 'AI 제작 게이트웨이 · 핸드오프' : 'AI CREATION GATEWAY · HANDOFF';
  String get forgeCopySpec => ko ? '마스터 빌드 스펙 복사' : 'Copy Master Build Spec';
  String get forgeCopiedSpec =>
      ko ? '마스터 빌드 스펙 복사됨' : 'Copied Master Build Spec';
  String get forgeCopiedSnackbar => ko
      ? '마스터 빌드 스펙을 복사했습니다 — Codex, Claude, Antigravity에 바로 붙여넣으세요.'
      : 'Copied Master Build Spec — ready for Codex, Claude, or Antigravity.';
  String get forgeLoadError => ko
      ? '이 발견을 Forge에서 불러올 수 없습니다.'
      : 'Could not load this discovery for Forge.';
  String get forgeMissingDiscovery => ko
      ? '이 발견은 더 이상 별자리에 존재하지 않습니다.'
      : 'This discovery is no longer in your Constellation.';

  String forgeModeLabel(ForgeBuildMode mode) {
    if (!ko) return '${mode.label} · ${mode.horizon}';
    return switch (mode) {
      ForgeBuildMode.weekendPrototype => '주말 프로토타입 · 1-3일',
      ForgeBuildMode.soloApp => '1인 앱 · 7일',
      ForgeBuildMode.physicalArtifact => '촉각 오브제 · 3-7일',
      ForgeBuildMode.communityExperiment => '소규모 실험 · 3-5일',
    };
  }

  // ── Settings (Sleek Editorial) ───────────────────────────────────────────
  String get settingsEyebrow => ko ? 'SETTINGS' : 'SETTINGS';
  String get settingsHeading => ko ? '나만의 하늘 다듬기' : 'Shape your sky';
  String get sectionLanguage => ko ? '언어 · LANGUAGE' : 'LANGUAGE';
  String get langAuto => ko ? '시스템 자동' : 'Auto';
  String get langKo => '한국어';
  String get langEn => 'English';
  String get sectionUniversePack => ko ? '유니버스 팩' : 'UNIVERSE PACK';
  String get sectionWorldEvents => ko ? '월드 이벤트 & 데일리 시그널' : 'WORLD EVENTS';
  String get sectionSkyMood => ko ? '하늘 분위기 & 취향 공명' : 'SKY MOOD & TASTE';
  String get sectionFeelFeedback => ko ? '촉각 & 사운드' : 'FEEL & FEEDBACK';
  String get sectionExperience => ko ? '감각 & 언어' : 'EXPERIENCE';
  String get sectionSkySession => ko ? '하늘 세션' : 'SKY SESSION';
  String get sectionUtilities => ko ? '관리' : 'UTILITIES';
  String get sectionLiveSync => ko ? '라이브 유니버스 동기화' : 'LIVING UNIVERSE';
  String get languageRowLabel => ko ? '언어' : 'Language';
  String get liveSyncRowLabel => ko ? '라이브 유니버스' : 'Living Universe';

  String get corePackBadge => ko ? '코어 팩' : 'CORE PACK';
  String get themePackBadge => ko ? '테마 팩' : 'THEME PACK';
  String get activeLayerBadge => ko ? '적용 중' : 'ACTIVE LAYER';
  String get todaySignalBadge => ko ? '오늘의 시그널' : 'TODAY · LIVE';
  String get dailyDropBadge => ko ? '데일리 시그널' : 'DAILY SIGNAL';
  String get worldEventBadge => ko ? '월드 이벤트' : 'WORLD EVENT';
  String packStats(int atoms, int discoveries) => ko
      ? '생각 $atoms개 · 큐레이션 영감 $discoveries개'
      : '$atoms thoughts · $discoveries curated sparks';

  String get olderSignalsExpand => ko ? '이전 데일리 시그널 보기' : 'Past daily signals';
  String get olderSignalsCollapse => ko ? '이전 시그널 접기' : 'Hide past signals';

  String moodLabel(SkyMood mood) {
    if (!ko) return mood.label;
    return switch (mood) {
      SkyMood.open => '열린 하늘',
      SkyMood.playful => '유쾌한',
      SkyMood.quiet => '고요한',
      SkyMood.inventive => '발명가',
      SkyMood.weird => '기묘한',
    };
  }

  String moodSubtitle(SkyMood mood) {
    if (!ko) return mood.subtitle;
    return switch (mood) {
      SkyMood.open => '모든 영역을 60/25/15 비율로 균형 있게 띄웁니다.',
      SkyMood.playful => '장난기, 게임 메커닉, 의외의 기쁨 쪽으로 부드럽게 기울입니다.',
      SkyMood.quiet => '고요함, 촉각 공예, 느린 사색 중심으로 하늘을 차분하게 빚습니다.',
      SkyMood.inventive => '기술, 메커닉, 실험적 프로토타입 중심으로 영감을 모읍니다.',
      SkyMood.weird => '낯선 세계관, 경이감, 독창적인 미학 조합을 더 자주 띄웁니다.',
    };
  }

  String categoryName(IdeaCategory category) {
    if (!ko) {
      return switch (category) {
        IdeaCategory.visualMotif => 'Visual Motif',
        IdeaCategory.businessModel => 'Business Model',
        _ => '${category.name[0].toUpperCase()}${category.name.substring(1)}',
      };
    }
    return switch (category) {
      IdeaCategory.concept => '개념',
      IdeaCategory.desire => '욕망',
      IdeaCategory.problem => '문제',
      IdeaCategory.mechanism => '메커닉',
      IdeaCategory.technology => '기술',
      IdeaCategory.worldview => '세계관',
      IdeaCategory.emotion => '감정',
      IdeaCategory.visualMotif => '시각 모티프',
      IdeaCategory.medium => '매체',
      IdeaCategory.businessModel => '비즈니스',
      IdeaCategory.constraint => '제약',
    };
  }

  String get tasteEmptyHint => ko
      ? '탭·충돌·보관할수록 내 취향에 맞춰 하늘이 조용히 적응합니다 (60/25/15).'
      : 'Your sky adapts quietly as you tap, collide, and keep (60/25/15).';
  String tasteResonanceLine(List<IdeaCategory> categories, int signals) {
    final joined = categories.map(categoryName).join(' · ');
    return ko
        ? '공명 영역: $joined ($signals회 학습)'
        : 'Resonance: $joined ($signals signals)';
  }

  String get resetLabel => ko ? '초기화' : 'Reset';
  String get hapticsTitle => ko ? '촉각 햅틱' : 'Tactile Haptics';
  String get hapticsSubtitle => ko
      ? '구름 확장과 충돌 시 섬세한 진동 피드백'
      : 'Subtle taps on cloud expansion and collision';
  String get soundTitle => ko ? '잔잔한 사운드' : 'Subtle Sound';
  String get soundSubtitle => ko
      ? '터치와 융합 순간에 울리는 하모닉 차임'
      : 'Quiet acoustic resonance on touch and sparks';
  String get refreshSkyLabel => ko ? '하늘 새로고침' : 'Refresh the Sky';
  String get refreshSkyHint => ko
      ? '저장된 별자리는 그대로 두고 새로운 생각 구름 조합을 띄웁니다.'
      : 'Gathers a fresh drifting cluster without affecting your Constellation.';
  String get replayGuideLabel => ko ? '하늘 가이드 다시 보기' : 'Replay Sky Guide';
  String get syncConnectedDefault => ko
      ? '매일 06:00 KST 자동 업데이트 및 라이브 이벤트 연결됨'
      : 'Connected for live daily drops and world events.';
  String get syncOfflineDefault => ko
      ? '오프라인 우선 모드 · 기본 팩 & 이벤트 준비 완료'
      : 'Offline-first mode · Bundled packs & events ready.';
  String get syncNowLabel => ko ? '동기화' : 'Sync';
  String get syncingLabel => ko ? '동기화 중…' : 'Syncing…';
  String syncStatusMessage(
    SyncReport? report, {
    required bool remoteConfigured,
  }) {
    if (report == null) {
      return remoteConfigured ? syncConnectedDefault : syncOfflineDefault;
    }
    return switch (report.outcome) {
      SyncOutcome.upToDate => ko ? '최신 유니버스 상태입니다' : 'Universe is up to date.',
      SyncOutcome.synced =>
        ko
            ? '새 팩 ${report.downloadedPackIds.length}개를 반영했어요'
            : 'Synced ${report.downloadedPackIds.length} pack(s).',
      SyncOutcome.offlineUnconfigured => syncOfflineDefault,
      SyncOutcome.failedFallback =>
        ko ? '오프라인 캐시로 실행 중입니다' : 'Using local cache (offline).',
    };
  }

  String get packLoadError =>
      ko ? '유니버스 팩을 불러오지 못했습니다.' : 'Universe packs could not be loaded.';
}
