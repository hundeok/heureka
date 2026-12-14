import 'dart:math';

import '../entities/idea_atom.dart';

/// On-device implicit taste profile (Blueprint §21: 60% familiar / 25% adjacent / 15% Black Swan).
/// Pure Dart, zero external dependencies, privacy-first local state.
class UserTasteTracker {
  final Map<IdeaCategory, double> _categoryScores = {};
  final Map<String, double> _tagScores = {};
  final Set<String> _dismissedAtomIds = {};
  int _signalCount = 0;

  int get signalCount => _signalCount;
  bool get hasSignals => _signalCount > 0;
  Map<IdeaCategory, double> get categoryWeights =>
      Map<IdeaCategory, double>.unmodifiable(_categoryScores);

  void recordTap(IdeaAtom atom) => _applyWeight(atom, 1.0);

  void recordCollision(IdeaAtom first, IdeaAtom second) {
    _applyWeight(first, 2.0);
    _applyWeight(second, 2.0);
  }

  void recordSaveOrMutate(Iterable<IdeaAtom> atoms) {
    for (final atom in atoms) {
      _applyWeight(atom, 4.0);
    }
  }

  void recordFlick(IdeaAtom atom) {
    _dismissedAtomIds.add(atom.id);
    _applyWeight(atom, -2.0);
  }

  void _applyWeight(IdeaAtom atom, double delta) {
    _signalCount++;
    _categoryScores[atom.category] =
        (_categoryScores[atom.category] ?? 0) + delta;
    for (final tag in atom.tags) {
      _tagScores[tag] = (_tagScores[tag] ?? 0) + delta * 0.5;
    }
  }

  double affinityScore(IdeaAtom atom) {
    var score = _categoryScores[atom.category] ?? 0;
    for (final tag in atom.tags) {
      score += _tagScores[tag] ?? 0;
    }
    if (_dismissedAtomIds.contains(atom.id)) {
      score -= 3.0;
    }
    return score;
  }

  /// Selects atoms balancing 60% familiar / 25% adjacent / 15% unexpected Black Swan
  /// once behavioral signals exist. Falls back to deterministic seed shuffle on cold start.
  List<IdeaAtom> selectBalanced(
    List<IdeaAtom> pool, {
    required int count,
    required int seed,
  }) {
    if (pool.isEmpty || count <= 0) return const [];
    final clampedCount = min(count, pool.length);
    if (!hasSignals) {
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

    final familiarTarget = max(1, (clampedCount * 0.60).round());
    final blackSwanTarget = max(1, (clampedCount * 0.15).round());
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
