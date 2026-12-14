import 'package:equatable/equatable.dart';

import '../entities/atom_edge.dart';
import '../entities/discovery.dart';
import '../entities/idea_atom.dart';

enum BranchExpansionSource { remote, localFallback }

class BranchExpansionResult extends Equatable {
  const BranchExpansionResult({
    this.atoms = const [],
    this.edges = const [],
    this.discoveries = const [],
    this.source = BranchExpansionSource.localFallback,
  });

  static const BranchExpansionResult empty = BranchExpansionResult();

  final List<IdeaAtom> atoms;
  final List<AtomEdge> edges;
  final List<Discovery> discoveries;
  final BranchExpansionSource source;

  bool get isEmpty => atoms.isEmpty && edges.isEmpty && discoveries.isEmpty;

  @override
  List<Object?> get props => [atoms, edges, discoveries, source];
}

/// Contract for Stage 2 infinite deep-branch expansion (`POST /v1/expand`).
///
/// Triggered when local direct 1-hop neighbors of a tapped cloud are exhausted.
/// Implementations must never throw into UI interaction paths — offline or
/// timeout scenarios must degrade silently to [BranchExpansionResult.empty].
abstract class DeepBranchExpander {
  Future<BranchExpansionResult> expandBranch({
    required IdeaAtom sourceAtom,
    required Set<String> visibleAtomIds,
    required Set<String> knownAtomIds,
    required Map<IdeaCategory, double> tasteWeights,
    int limit = 2,
  });
}
