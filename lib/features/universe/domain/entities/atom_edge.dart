import 'package:equatable/equatable.dart';

enum AtomRelationType {
  related,
  enables,
  contrasts,
  resembles,
  solves,
  amplifies,
  transforms,
  reflects,
}

enum EdgeDirectionality {
  directed,
  bidirectional,
}

class AtomEdge extends Equatable {
  const AtomEdge({
    required this.sourceAtomId,
    required this.targetAtomId,
    required this.type,
    required this.directionality,
    required this.weight,
  });

  final String sourceAtomId;
  final String targetAtomId;
  final AtomRelationType type;
  final EdgeDirectionality directionality;
  final double weight;

  AtomEdge copyWith({
    String? sourceAtomId,
    String? targetAtomId,
    AtomRelationType? type,
    EdgeDirectionality? directionality,
    double? weight,
  }) {
    return AtomEdge(
      sourceAtomId: sourceAtomId ?? this.sourceAtomId,
      targetAtomId: targetAtomId ?? this.targetAtomId,
      type: type ?? this.type,
      directionality: directionality ?? this.directionality,
      weight: weight ?? this.weight,
    );
  }

  @override
  List<Object?> get props => [
        sourceAtomId,
        targetAtomId,
        type,
        directionality,
        weight,
      ];
}
