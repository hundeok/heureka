import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/universe/domain/entities/discovery.dart';
import '../../features/universe/domain/entities/discovery_lineage.dart';
import '../../features/universe/domain/entities/idea_atom.dart';
import '../../features/universe/domain/entities/pack_manifest.dart';
import '../../features/universe/domain/entities/world_event.dart';
import 'sky_locale.dart';
import 'sky_strings.dart';

class LocalizedAtomCopy {
  const LocalizedAtomCopy({required this.label, required this.summary});
  final String label;
  final String summary;
}

class LocalizedDiscoveryCopy {
  const LocalizedDiscoveryCopy({
    required this.title,
    required this.pitch,
    required this.whyItWorks,
    required this.possibleForms,
    required this.tags,
  });

  final String title;
  final String pitch;
  final String whyItWorks;
  final List<String> possibleForms;
  final List<String> tags;
}

class LocalizedMutationCopy {
  const LocalizedMutationCopy({
    required this.label,
    required this.title,
    required this.pitch,
    required this.whyItWorks,
    required this.possibleForms,
  });

  final String label;
  final String title;
  final String pitch;
  final String whyItWorks;
  final List<String> possibleForms;
}

class LocalizedMetaCopy {
  const LocalizedMetaCopy({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
}

/// Companion Korean content localization dictionary loaded from
/// `assets/data/l10n_ko.json`. Keeps bundled English pack files & SHA-256
/// checksums 100% untouched while enabling <1ms live EN ↔ KO switching.
class SkyContentL10n {
  const SkyContentL10n({
    this.atoms = const {},
    this.discoveries = const {},
    this.mutations = const {},
    this.packs = const {},
    this.events = const {},
  });

  static const SkyContentL10n empty = SkyContentL10n();

  final Map<String, LocalizedAtomCopy> atoms;
  final Map<String, LocalizedDiscoveryCopy> discoveries;
  final Map<String, LocalizedMutationCopy> mutations;
  final Map<String, LocalizedMetaCopy> packs;
  final Map<String, LocalizedMetaCopy> events;

  factory SkyContentL10n.fromJson(Map<String, Object?> json) {
    final atomMap = <String, LocalizedAtomCopy>{};
    final rawAtoms = json['atoms'];
    if (rawAtoms is Map) {
      for (final entry in rawAtoms.entries) {
        final key = entry.key;
        final val = entry.value;
        if (key is String && val is Map) {
          final label = val['label'];
          final summary = val['summary'];
          if (label is String && summary is String) {
            atomMap[key] = LocalizedAtomCopy(label: label, summary: summary);
          }
        }
      }
    }

    final discMap = <String, LocalizedDiscoveryCopy>{};
    final rawDisc = json['discoveries'];
    if (rawDisc is Map) {
      for (final entry in rawDisc.entries) {
        final key = entry.key;
        final val = entry.value;
        if (key is String && val is Map) {
          final title = val['title'];
          final pitch = val['pitch'];
          final why = val['whyItWorks'];
          if (title is String && pitch is String && why is String) {
            discMap[key] = LocalizedDiscoveryCopy(
              title: title,
              pitch: pitch,
              whyItWorks: why,
              possibleForms: (val['possibleForms'] is List)
                  ? (val['possibleForms'] as List).whereType<String>().toList(
                      growable: false,
                    )
                  : const [],
              tags: (val['tags'] is List)
                  ? (val['tags'] as List).whereType<String>().toList(
                      growable: false,
                    )
                  : const [],
            );
          }
        }
      }
    }

    final mutMap = <String, LocalizedMutationCopy>{};
    final rawMut = json['mutations'];
    if (rawMut is Map) {
      for (final entry in rawMut.entries) {
        final key = entry.key;
        final val = entry.value;
        if (key is String && val is Map) {
          final label = val['label'];
          final title = val['title'];
          final pitch = val['pitch'];
          final why = val['whyItWorks'];
          if (label is String &&
              title is String &&
              pitch is String &&
              why is String) {
            mutMap[key] = LocalizedMutationCopy(
              label: label,
              title: title,
              pitch: pitch,
              whyItWorks: why,
              possibleForms: (val['possibleForms'] is List)
                  ? (val['possibleForms'] as List).whereType<String>().toList(
                      growable: false,
                    )
                  : const [],
            );
          }
        }
      }
    }

    final packMap = <String, LocalizedMetaCopy>{};
    final rawPacks = json['packs'];
    if (rawPacks is Map) {
      for (final entry in rawPacks.entries) {
        final key = entry.key;
        final val = entry.value;
        if (key is String && val is Map) {
          final title = val['name'];
          final sub = val['description'];
          if (title is String && sub is String) {
            packMap[key] = LocalizedMetaCopy(title: title, subtitle: sub);
          }
        }
      }
    }

    final eventMap = <String, LocalizedMetaCopy>{};
    final rawEvents = json['events'];
    if (rawEvents is Map) {
      for (final entry in rawEvents.entries) {
        final key = entry.key;
        final val = entry.value;
        if (key is String && val is Map) {
          final title = val['title'];
          final sub = val['subtitle'];
          if (title is String && sub is String) {
            eventMap[key] = LocalizedMetaCopy(title: title, subtitle: sub);
          }
        }
      }
    }

    return SkyContentL10n(
      atoms: Map<String, LocalizedAtomCopy>.unmodifiable(atomMap),
      discoveries: Map<String, LocalizedDiscoveryCopy>.unmodifiable(discMap),
      mutations: Map<String, LocalizedMutationCopy>.unmodifiable(mutMap),
      packs: Map<String, LocalizedMetaCopy>.unmodifiable(packMap),
      events: Map<String, LocalizedMetaCopy>.unmodifiable(eventMap),
    );
  }

  String atomLabel(IdeaAtom atom, SkyLanguage lang) {
    if (!lang.isKorean) return atom.label;
    final fromBundle = atoms[atom.id]?.label;
    if (fromBundle != null && fromBundle.trim().isNotEmpty) return fromBundle;
    final inline = atom.labelKo?.trim();
    if (inline != null && inline.isNotEmpty) return inline;
    return atom.label;
  }

  String atomLabelById(String atomId, String fallback, SkyLanguage lang) {
    if (!lang.isKorean) return fallback;
    return atoms[atomId]?.label ?? fallback;
  }

  String atomSummary(IdeaAtom atom, SkyLanguage lang) {
    if (!lang.isKorean) return atom.summary;
    final fromBundle = atoms[atom.id]?.summary;
    if (fromBundle != null && fromBundle.trim().isNotEmpty) return fromBundle;
    final inline = atom.summaryKo?.trim();
    if (inline != null && inline.isNotEmpty) return inline;
    return atom.summary;
  }

  String packName(PackManifestEntry entry, SkyLanguage lang) {
    if (!lang.isKorean) return entry.name;
    final exact = packs[entry.id]?.title;
    if (exact != null) return exact;
    if (entry.name.startsWith('Daily Signal · ')) {
      return entry.name.replaceFirst('Daily Signal · ', '오늘의 시그널 · ');
    }
    return entry.name;
  }

  String packDescription(PackManifestEntry entry, SkyLanguage lang) {
    if (!lang.isKorean) return entry.description;
    return packs[entry.id]?.subtitle ?? entry.description;
  }

  String eventTitle(WorldEvent event, SkyLanguage lang) {
    if (!lang.isKorean) return event.title;
    final exact = events[event.id]?.title;
    if (exact != null) return exact;
    if (event.title.startsWith('Daily Signal · ')) {
      return event.title.replaceFirst('Daily Signal · ', '오늘의 시그널 · ');
    }
    return event.title;
  }

  String eventSubtitle(WorldEvent event, SkyLanguage lang) {
    if (!lang.isKorean) return event.subtitle;
    final exact = events[event.id]?.subtitle;
    if (exact != null) return exact;
    final match = RegExp(
      r'^(\d+)\s+freshly distilled',
    ).firstMatch(event.subtitle);
    if (match != null) {
      return '과학·디자인·문화에서 매일 정제한 신선한 아이디어 ${match.group(1)}개.';
    }
    return event.subtitle;
  }

  /// Localizes a curated, mutated, or synthesized [Discovery] for display in
  /// Korean without mutating the underlying persisted English canonical ID.
  Discovery localizeDiscovery(
    Discovery discovery,
    SkyLanguage lang, {
    List<String> localizedIngredients = const [],
  }) {
    if (!lang.isKorean) return discovery;

    // 1. Exact curated discovery lookup
    final exact = discoveries[discovery.id];
    if (exact != null) {
      final localizedMutations = discovery.mutations
          .map((m) => _localizeMutation(discovery.id, m))
          .toList(growable: false);
      return discovery.copyWith(
        title: exact.title,
        pitch: exact.pitch,
        whyItWorks: exact.whyItWorks,
        possibleForms: exact.possibleForms.isNotEmpty
            ? exact.possibleForms
            : discovery.possibleForms,
        tags: exact.tags.isNotEmpty ? exact.tags : discovery.tags,
        mutations: localizedMutations,
      );
    }

    // 2. Derived mutation of a curated discovery (`<baseId>::mut::<axis>`)
    final mutSplit = discovery.id.split('::mut::');
    if (mutSplit.length == 2) {
      final key = '${mutSplit[0]}::${mutSplit[1]}';
      final exactMut = mutations[key];
      if (exactMut != null) {
        final localizedNext = discovery.mutations
            .map((m) => _localizeMutation(mutSplit[0], m))
            .toList(growable: false);
        return discovery.copyWith(
          title: exactMut.title,
          pitch: exactMut.pitch,
          whyItWorks: exactMut.whyItWorks,
          possibleForms: exactMut.possibleForms.isNotEmpty
              ? exactMut.possibleForms
              : discovery.possibleForms,
          mutations: localizedNext,
        );
      }
    }

    // 2.5. Inline Korean fields delivered by live Daily Signal packs
    final inlineTitle = discovery.titleKo?.trim();
    final inlinePitch = discovery.pitchKo?.trim();
    final inlineWhy = discovery.whyItWorksKo?.trim();
    if (inlineTitle != null &&
        inlineTitle.isNotEmpty &&
        inlinePitch != null &&
        inlinePitch.isNotEmpty &&
        inlineWhy != null &&
        inlineWhy.isNotEmpty) {
      return discovery.copyWith(
        title: inlineTitle,
        pitch: inlinePitch,
        whyItWorks: inlineWhy,
        possibleForms: discovery.possibleFormsKo.isNotEmpty
            ? discovery.possibleFormsKo
            : _localizeForms(discovery.possibleForms),
        mutations: discovery.mutations
            .map((m) => _localizeGenericMutation(m, inlineTitle))
            .toList(growable: false),
      );
    }

    // 3. If already Korean (e.g. from live `v1-fuse` in Korean), return as-is
    if (_containsHangul(discovery.title)) {
      return discovery.copyWith(
        mutations: discovery.mutations
            .map((m) => _localizeGenericMutation(m, discovery.title))
            .toList(growable: false),
      );
    }

    // 4. Deterministic editorial Korean fallback for offline Tier-2 / Gen 2+
    final ing = localizedIngredients.isNotEmpty
        ? localizedIngredients
        : discovery.atomIds
              .map((id) => atoms[id]?.label ?? id.replaceAll('_', ' '))
              .toList(growable: false);
    final gen = discovery.lineage?.generation ?? 1;
    final parentId = discovery.lineage?.parentDiscoveryId;
    final parentKoTitle = parentId != null
        ? discoveries[parentId]?.title
        : null;
    final a = parentKoTitle ?? (ing.isNotEmpty ? ing.first : discovery.title);
    final b = ing.length > 1 ? ing.last : '';

    final koTitle = b.isNotEmpty ? '$a × $b' : a;
    final koPitch = b.isNotEmpty
        ? '$a의 결에 $b의 세계를 겹쳐, 설명 없이도 손끝으로 바로 체감되는 새로운 방향을 엽니다.'
        : '$a의 핵심 매력을 한층 응축해 일상의 짧은 틈에서 꺼내 쓸 수 있는 형태로 풀어냅니다.';
    final koWhy = b.isNotEmpty
        ? '서로 다른 감각의 ${KoJosa.and(a)} $b가 만나 $gen세대 조합으로 확장되면서, 익숙한 기능 이상의 정서적 여운을 만듭니다.'
        : '$a에서 출발한 영감을 $gen세대로 발전시켜 선명한 컨셉과 촉각적 완성도를 동시에 확보합니다.';

    return discovery.copyWith(
      title: koTitle,
      pitch: koPitch,
      whyItWorks: koWhy,
      possibleForms: _localizeForms(discovery.possibleForms),
      mutations: discovery.mutations
          .map((m) => _localizeGenericMutation(m, koTitle))
          .toList(growable: false),
    );
  }

  DiscoveryMutation _localizeMutation(
    String baseDiscoveryId,
    DiscoveryMutation m,
  ) {
    final exact = mutations['$baseDiscoveryId::${m.axis.name}'];
    if (exact != null) {
      return DiscoveryMutation(
        axis: m.axis,
        label: exact.label,
        title: exact.title,
        pitch: exact.pitch,
        whyItWorks: exact.whyItWorks,
        possibleForms: exact.possibleForms.isNotEmpty
            ? exact.possibleForms
            : m.possibleForms,
        tags: m.tags,
      );
    }
    return _localizeGenericMutation(m, m.title);
  }

  DiscoveryMutation _localizeGenericMutation(
    DiscoveryMutation m,
    String baseTitle,
  ) {
    if (_containsHangul(m.label) && _containsHangul(m.title)) return m;
    return switch (m.axis) {
      MutationAxis.smaller => DiscoveryMutation(
        axis: m.axis,
        label: '더 작고 가볍게',
        title: '1분 $baseTitle',
        pitch: '"$baseTitle"의 군더더기를 걷어내고 하루 30초의 작은 제스처 하나로 응축합니다.',
        whyItWorks: '복잡한 설정을 없애면 주머니 속 짧은 틈새에도 자연스럽게 스며듭니다.',
        possibleForms: const ['홈 위젯', '단일 화면 앱', '데일리 토이'],
        tags: m.tags,
      ),
      MutationAxis.game => DiscoveryMutation(
        axis: m.axis,
        label: '게임으로 바꾸기',
        title: '$baseTitle: 플레이 루프',
        pitch: '"$baseTitle"에 차분한 비동기 규칙과 발견의 리듬을 얹어 놀이로 재해석합니다.',
        whyItWorks: '부드러운 탐색 루프는 정적인 도구보다 훨씬 오래 사람들을 머물게 합니다.',
        possibleForms: const ['비동기 모바일 게임', '테이블탑 프로토타입', '플레이어블 월드'],
        tags: m.tags,
      ),
      MutationAxis.stranger => DiscoveryMutation(
        axis: m.axis,
        label: '더 기묘하게',
        title: '낯선 $baseTitle',
        pitch: '"$baseTitle"을 안전한 실용성 바깥의 시적이고 기묘한 실험으로 밀어붙입니다.',
        whyItWorks: '익숙한 문법을 살짝 비틀면 대중적인 앱들이 놓치는 독보적인 매력이 드러납니다.',
        possibleForms: const ['실험적 토이', '인터랙티브 설치', '사변적 스터디'],
        tags: m.tags,
      ),
      MutationAxis.withoutAi => DiscoveryMutation(
        axis: m.axis,
        label: 'AI 없이 만들기',
        title: '아날로그 $baseTitle',
        pitch: '서버와 모델 없이 순수한 결정론적 규칙과 손맛만으로 "$baseTitle"을 구현합니다.',
        whyItWorks: '오프라인에서 즉각 반응하는 구조는 신뢰감 있고 오래 질리지 않습니다.',
        possibleForms: const ['오프라인 도구', '아날로그 키트', '미니멀 앱'],
        tags: m.tags,
      ),
      MutationAxis.soloBuildable => DiscoveryMutation(
        axis: m.axis,
        label: '주말 1인 제작',
        title: '주말판 $baseTitle',
        pitch: '핵심 감각 하나만 남겨 48시간 안에 혼자 만들어볼 수 있는 프로토타입으로 좁힙니다.',
        whyItWorks: '거대한 인프라보다 주말에 직접 만져보는 첫 경험이 훨씬 빠른 답을 줍니다.',
        possibleForms: const ['주말 프로토타입', '인디 모바일 앱', '웹 토이'],
        tags: m.tags,
      ),
      MutationAxis.physical => DiscoveryMutation(
        axis: m.axis,
        label: '물리적 오브제로',
        title: '촉각 $baseTitle',
        pitch: '"$baseTitle"을 유리 화면 밖으로 꺼내 손에 쥘 수 있는 종이·오브제로 옮깁니다.',
        whyItWorks: '물리적 무게와 질감은 아이디어에 공간 속 고요한 존재감을 부여합니다.',
        possibleForms: const ['데스크 오브제', '인쇄 에디션', '하드웨어 토이'],
        tags: m.tags,
      ),
      MutationAxis.social => DiscoveryMutation(
        axis: m.axis,
        label: '함께하는 경험으로',
        title: '작은 모임 $baseTitle',
        pitch: '공개 피드 대신 3~5명의 가까운 친구들이 함께 키워가는 조용한 공유 경험으로 엽니다.',
        whyItWorks: '신뢰가 높은 작은 서클에서는 부담 없이 따뜻한 공명이 일어납니다.',
        possibleForms: const ['소규모 서클 앱', '협동 토이', '커뮤니티 리추얼'],
        tags: m.tags,
      ),
    };
  }

  List<String> _localizeForms(List<String> forms) {
    const map = <String, String>{
      'Hardware': '하드웨어',
      'Architecture': '건축 요소',
      'App': '앱',
      'Async Mobile App': '비동기 모바일 앱',
      'Community Mechanic': '커뮤니티 메커닉',
      'Social Experiment': '소셜 실험',
      'Ambient Tool': '앰비언트 도구',
      'Connected Object': '커넥티드 오브제',
      'Mobile Companion': '모바일 컴패니언',
      'Interactive Toy': '인터랙티브 토이',
      'Visual Journal': '비주얼 저널',
      'Art Installation': '아트 인스톨레이션',
      'Mobile Experience': '모바일 경험',
      'Weekend Prototype': '주말 프로토타입',
      'Local-First Tool': '로컬 우선 도구',
      'Protocol Prototype': '프로토콜 프로토타입',
      'Utility App': '유틸리티 앱',
      'Cozy Strategy Game': '코지 전략 게임',
      'Interactive Essay': '인터랙티브 에세이',
      'Indie Game': '인디 게임',
      'Interactive Zine': '인터랙티브 진',
      'Creative Tool': '크리에이티브 툴',
      'Interactive Exhibition': '인터랙티브 전시',
      'Hardware Concept': '하드웨어 컨셉',
      'Creative App': '크리에이티브 앱',
      'Hardware Prototype': '하드웨어 프로토타입',
      'Editorial App': '에디토리얼 앱',
      'Physical Artifact': '물리적 오브제',
      'Micro-App': '마이크로 앱',
      'Single-Purpose App': '단일 목적 앱',
      'Minimalist Toy': '미니멀 토이',
      'Hardware Study': '하드웨어 스터디',
      'Community Platform': '커뮤니티 플랫폼',
      'Indie Co-op': '인디 협동조합',
      'Civic Prototype': '시민 프로토타입',
      'Interactive Prototype': '인터랙티브 프로토타입',
      'Playable Study': '플레이어블 스터디',
      'Evolved Prototype': '진화 프로토타입',
    };
    return forms.map((f) => map[f] ?? f).toList(growable: false);
  }

  static bool _containsHangul(String text) =>
      RegExp(r'[\uAC00-\uD7A3]').hasMatch(text);
}

final skyContentL10nProvider = FutureProvider<SkyContentL10n>((ref) async {
  try {
    final raw = await rootBundle.loadString('assets/data/l10n_ko.json');
    final Object? decoded = json.decode(raw);
    if (decoded is Map<String, Object?>) {
      return SkyContentL10n.fromJson(decoded);
    }
    if (decoded is Map) {
      return SkyContentL10n.fromJson(
        decoded.map((key, value) => MapEntry(key.toString(), value)),
      );
    }
  } catch (_) {
    // Graceful fallback to English labels if localization bundle is absent.
  }
  return SkyContentL10n.empty;
});
