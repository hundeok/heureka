import 'package:equatable/equatable.dart';

import 'atom_edge.dart';
import 'discovery.dart';
import 'idea_atom.dart';
import 'pack_manifest.dart';

class UniversePack extends Equatable {
  const UniversePack({
    required this.id,
    required this.name,
    required this.description,
    required this.version,
    required this.atoms,
    required this.edges,
    required this.discoveries,
    this.schemaVersion = 1,
    this.kind = PackKind.core,
    this.publishedAt,
  });

  final String id;
  final String name;
  final String description;
  final String version;
  final int schemaVersion;
  final PackKind kind;
  final DateTime? publishedAt;
  final List<IdeaAtom> atoms;
  final List<AtomEdge> edges;
  final List<Discovery> discoveries;

  UniversePack copyWith({
    String? id,
    String? name,
    String? description,
    String? version,
    int? schemaVersion,
    PackKind? kind,
    DateTime? publishedAt,
    List<IdeaAtom>? atoms,
    List<AtomEdge>? edges,
    List<Discovery>? discoveries,
  }) {
    return UniversePack(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      version: version ?? this.version,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      kind: kind ?? this.kind,
      publishedAt: publishedAt ?? this.publishedAt,
      atoms: atoms ?? this.atoms,
      edges: edges ?? this.edges,
      discoveries: discoveries ?? this.discoveries,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    version,
    schemaVersion,
    kind,
    publishedAt,
    atoms,
    edges,
    discoveries,
  ];
}
