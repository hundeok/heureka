import 'dart:convert';
import 'dart:math';

import 'package:equatable/equatable.dart';

import '../entities/idea_atom.dart';

/// Optional soft creative atmosphere seed (Blueprint §22).
/// Gently tilts cloud selection without ever becoming a filter wall or form.
enum SkyMood {
  open(
    label: 'Open Sky',
    subtitle: 'Balanced 60/25/15 drift across all domains',
  ),
  playful(
    label: 'Playful',
    subtitle: 'Tilts toward games, mischief, and surprising formats',
  ),
  quiet(
    label: 'Quiet',
    subtitle: 'Tilts toward calm acoustics, memory, and analog craft',
  ),
  inventive(
    label: 'Inventive',
    subtitle: 'Tilts toward mechanisms, calm tech, and real friction',
  ),
  weird(
    label: 'Strange',
    subtitle: 'Doubles Black Swan serendipity for bolder collisions',
  );

  const SkyMood({required this.label, required this.subtitle});

  final String label;
  final String subtitle;

  static SkyMood fromName(String? raw) {
    if (raw == null) return SkyMood.open;
    for (final value in SkyMood.values) {
      if (value.name == raw) return value;
    }
    return SkyMood.open;
  }
}

class TasteSnapshot extends Equatable {
  const TasteSnapshot({
    this.categoryScores = const {},
    this.tagScores = const {},
    this.dismissedAtomIds = const {},
    this.signalCount = 0,
    this.activeMood = SkyMood.open,
  });

  static const TasteSnapshot empty = TasteSnapshot();

  final Map<IdeaCategory, double> categoryScores;
  final Map<String, double> tagScores;
  final Set<String> dismissedAtomIds;
  final int signalCount;
  final SkyMood activeMood;

  String toJsonString() {
    return json.encode({
      'signalCount': signalCount,
      'activeMood': activeMood.name,
      'categoryScores': {
        for (final entry in categoryScores.entries)
          entry.key.name: double.parse(entry.value.toStringAsFixed(3)),
      },
      'tagScores': {
        for (final entry in tagScores.entries)
          entry.key: double.parse(entry.value.toStringAsFixed(3)),
      },
      'dismissedAtomIds': dismissedAtomIds.toList(growable: false)..sort(),
    });
  }

  static TasteSnapshot fromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return TasteSnapshot.empty;
    try {
      final Object? decoded = json.decode(raw);
      if (decoded is! Map) return TasteSnapshot.empty;

      final catScores = <IdeaCategory, double>{};
      final rawCats = decoded['categoryScores'];
      if (rawCats is Map) {
        for (final entry in rawCats.entries) {
          final key = entry.key;
          final val = entry.value;
          if (key is! String || val is! num || !val.isFinite) continue;
          for (final cat in IdeaCategory.values) {
            if (cat.name == key) {
              catScores[cat] = val.toDouble();
              break;
            }
          }
        }
      }

      final tagScores = <String, double>{};
      final rawTags = decoded['tagScores'];
      if (rawTags is Map) {
        for (final entry in rawTags.entries) {
          final key = entry.key;
          final val = entry.value;
          if (key is String && val is num && val.isFinite) {
            tagScores[key] = val.toDouble();
          }
        }
      }

      final dismissed = <String>{};
      final rawDismissed = decoded['dismissedAtomIds'];
      if (rawDismissed is List) {
        for (final item in rawDismissed) {
          if (item is String && item.trim().isNotEmpty) {
            dismissed.add(item);
          }
        }
      }

      final rawSignals = decoded['signalCount'];
      final signalCount = rawSignals is int && rawSignals >= 0 ? rawSignals : 0;
      final moodName = decoded['activeMood'] is String
          ? decoded['activeMood'] as String
          : null;

      return TasteSnapshot(
        categoryScores: Map<IdeaCategory, double>.unmodifiable(catScores),
        tagScores: Map<String, double>.unmodifiable(tagScores),
        dismissedAtomIds: Set<String>.unmodifiable(dismissed),
        signalCount: signalCount,
        activeMood: SkyMood.fromName(moodName),
      );
    } catch (_) {
      return TasteSnapshot.empty;
    }
  }

  @override
  List<Object?> get props => [
    categoryScores,
    tagScores,
    dismissedAtomIds,
    signalCount,
    activeMood,
  ];
}

/// On-device implicit taste profile (Blueprint §21: 60% familiar / 25% adjacent / 15% Black Swan)
/// with optional soft [SkyMood] bias (Blueprint §22) and local snapshot persistence.
class UserTasteTracker {
  UserTasteTracker({this.onChanged});

  final void Function(TasteSnapshot snapshot)? onChanged;
  final Map<IdeaCategory, double> _categoryScores = {};
  final Map<String, double> _tagScores = {};
  final Set<String> _dismissedAtomIds = {};
  int _signalCount = 0;
  SkyMood _activeMood = SkyMood.open;

  int get signalCount => _signalCount;
  bool get hasSignals => _signalCount > 0;
  SkyMood get activeMood => _activeMood;
  Map<IdeaCategory, double> get categoryWeights =>
      Map<IdeaCategory, double>.unmodifiable(_categoryScores);

  List<IdeaCategory> dominantCategories({int limit = 3}) {
    if (_categoryScores.isEmpty || limit <= 0) return const [];
    final ranked =
        _categoryScores.entries.where((entry) => entry.value > 0).toList()
          ..sort((a, b) {
            final cmp = b.value.compareTo(a.value);
            return cmp != 0 ? cmp : a.key.index.compareTo(b.key.index);
          });
    return List<IdeaCategory>.unmodifiable(
      ranked.take(limit).map((entry) => entry.key),
    );
  }

  TasteSnapshot toSnapshot() => TasteSnapshot(
    categoryScores: Map<IdeaCategory, double>.unmodifiable(_categoryScores),
    tagScores: Map<String, double>.unmodifiable(_tagScores),
    dismissedAtomIds: Set<String>.unmodifiable(_dismissedAtomIds),
    signalCount: _signalCount,
    activeMood: _activeMood,
  );

  void hydrateFrom(TasteSnapshot snapshot) {
    _categoryScores
      ..clear()
      ..addAll(snapshot.categoryScores);
    _tagScores
      ..clear()
      ..addAll(snapshot.tagScores);
    _dismissedAtomIds
      ..clear()
      ..addAll(snapshot.dismissedAtomIds);
    _signalCount = snapshot.signalCount;
    _activeMood = snapshot.activeMood;
  }

  void setMood(SkyMood mood) {
    if (_activeMood == mood) return;
    _activeMood = mood;
    _emitChange();
  }

  void reset({bool keepMood = true}) {
    _categoryScores.clear();
    _tagScores.clear();
    _dismissedAtomIds.clear();
    _signalCount = 0;
    if (!keepMood) _activeMood = SkyMood.open;
    _emitChange();
  }

  void recordTap(IdeaAtom atom) => _applyWeight(atom, 1.0);

  void recordCollision(IdeaAtom first, IdeaAtom second) {
    _applyWeight(first, 2.0, emit: false);
    _applyWeight(second, 2.0);
  }

  void recordSaveOrMutate(Iterable<IdeaAtom> atoms) {
    var touched = false;
    for (final atom in atoms) {
      _applyWeight(atom, 4.0, emit: false);
      touched = true;
    }
    if (touched) _emitChange();
  }

  void recordFlick(IdeaAtom atom) {
    _dismissedAtomIds.add(atom.id);
    _applyWeight(atom, -2.0);
  }

  void _applyWeight(IdeaAtom atom, double delta, {bool emit = true}) {
    _signalCount++;
    _categoryScores[atom.category] =
        (_categoryScores[atom.category] ?? 0) + delta;
    for (final tag in atom.tags) {
      _tagScores[tag] = (_tagScores[tag] ?? 0) + delta * 0.5;
    }
    // Keep tag map bounded so persisted preferences stay compact.
    if (_tagScores.length > 80) {
      final weakest = _tagScores.entries.toList()
        ..sort((a, b) => a.value.abs().compareTo(b.value.abs()));
      for (final entry in weakest.take(_tagScores.length - 60)) {
        _tagScores.remove(entry.key);
      }
    }
    if (emit) _emitChange();
  }

  void _emitChange() {
    onChanged?.call(toSnapshot());
  }

  double _moodBias(IdeaAtom atom) {
    return switch (_activeMood) {
      SkyMood.open => 0.0,
      SkyMood.playful =>
        (const {
                  IdeaCategory.desire,
                  IdeaCategory.medium,
                  IdeaCategory.mechanism,
                }.contains(atom.category)
                ? 2.2
                : 0.0) +
            (atom.tags.any(
                  (t) => const {'play', 'game', 'humor', 'social'}.contains(t),
                )
                ? 1.5
                : 0.0),
      SkyMood.quiet =>
        (const {
                  IdeaCategory.emotion,
                  IdeaCategory.worldview,
                  IdeaCategory.visualMotif,
                }.contains(atom.category)
                ? 2.2
                : 0.0) +
            (atom.tags.any(
                  (t) => const {
                    'calm',
                    'night',
                    'craft',
                    'analog',
                    'memory',
                  }.contains(t),
                )
                ? 1.5
                : 0.0),
      SkyMood.inventive =>
        (const {
              IdeaCategory.technology,
              IdeaCategory.problem,
              IdeaCategory.mechanism,
              IdeaCategory.concept,
            }.contains(atom.category)
            ? 2.2
            : 0.0),
      SkyMood.weird =>
        (const {
                  IdeaCategory.worldview,
                  IdeaCategory.constraint,
                  IdeaCategory.concept,
                }.contains(atom.category)
                ? 1.8
                : 0.0) +
            atom.novelty * 2.4,
    };
  }

  double affinityScore(IdeaAtom atom) {
    var score = (_categoryScores[atom.category] ?? 0) + _moodBias(atom);
    for (final tag in atom.tags) {
      score += _tagScores[tag] ?? 0;
    }
    if (_dismissedAtomIds.contains(atom.id)) {
      score -= 3.0;
    }
    return score;
  }

  /// Selects atoms balancing 60% familiar / 25% adjacent / 15% unexpected Black Swan
  /// (or 50/20/30 in [SkyMood.weird]) once behavioral signals or a mood seed exist.
  /// Falls back to deterministic seed shuffle on pure cold start.
  List<IdeaAtom> selectBalanced(
    List<IdeaAtom> pool, {
    required int count,
    required int seed,
  }) {
    if (pool.isEmpty || count <= 0) return const [];
    final clampedCount = min(count, pool.length);
    if (!hasSignals && _activeMood == SkyMood.open) {
      return (pool.toList()..shuffle(Random(seed)))
          .take(clampedCount)
          .toList(growable: false);
    }

    final ranked = pool.toList()
      ..sort((a, b) {
        final cmp = affinityScore(b).compareTo(affinityScore(a));
        if (cmp != 0) return cmp;
        return a.id.compareTo(b.id);
      });

    final familiarShare = _activeMood == SkyMood.weird ? 0.50 : 0.60;
    final blackSwanShare = _activeMood == SkyMood.weird ? 0.30 : 0.15;
    final familiarTarget = max(1, (clampedCount * familiarShare).round());
    final blackSwanTarget = max(1, (clampedCount * blackSwanShare).round());
    final adjacentTarget = max(
      0,
      clampedCount - familiarTarget - blackSwanTarget,
    );

    final selected = <IdeaAtom>[];
    final used = <String>{};

    void takeFrom(Iterable<IdeaAtom> slice, int limit) {
      var taken = 0;
      for (final atom in slice) {
        if (taken >= limit || selected.length >= clampedCount) break;
        if (used.add(atom.id)) {
          selected.add(atom);
          taken++;
        }
      }
    }

    takeFrom(ranked, familiarTarget);

    final midStart = min(
      ranked.length,
      max(familiarTarget, ranked.length ~/ 3),
    );
    takeFrom(ranked.skip(midStart), adjacentTarget);

    final unexpected = ranked.reversed.where(
      (atom) => !_dismissedAtomIds.contains(atom.id),
    );
    takeFrom(unexpected, blackSwanTarget);
    takeFrom(ranked, clampedCount - selected.length);

    return List<IdeaAtom>.unmodifiable(selected);
  }
}
