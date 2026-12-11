import 'package:equatable/equatable.dart';

enum DiscoveryOriginType { curated, synthesized, mutated }

enum MutationAxis {
  smaller,
  game,
  stranger,
  withoutAi,
  soloBuildable,
  physical,
  social,
}

class DiscoveryMutation extends Equatable {
  const DiscoveryMutation({
    required this.axis,
    required this.label,
    required this.title,
    required this.pitch,
    required this.whyItWorks,
    required this.possibleForms,
    required this.tags,
  });

  final MutationAxis axis;
  final String label;
  final String title;
  final String pitch;
  final String whyItWorks;
  final List<String> possibleForms;
  final List<String> tags;

  DiscoveryMutation copyWith({
    MutationAxis? axis,
    String? label,
    String? title,
    String? pitch,
    String? whyItWorks,
    List<String>? possibleForms,
    List<String>? tags,
  }) {
    return DiscoveryMutation(
      axis: axis ?? this.axis,
      label: label ?? this.label,
      title: title ?? this.title,
      pitch: pitch ?? this.pitch,
      whyItWorks: whyItWorks ?? this.whyItWorks,
      possibleForms: possibleForms ?? this.possibleForms,
      tags: tags ?? this.tags,
    );
  }

  @override
  List<Object?> get props => [
    axis,
    label,
    title,
    pitch,
    whyItWorks,
    possibleForms,
    tags,
  ];
}

class DiscoveryLineage extends Equatable {
  const DiscoveryLineage({
    required this.originType,
    this.parentDiscoveryId,
    this.mutationAxis,
    this.sourcePackId,
    this.generation = 1,
    this.ancestorAtomIds = const [],
  });

  final DiscoveryOriginType originType;
  final String? parentDiscoveryId;
  final MutationAxis? mutationAxis;
  final String? sourcePackId;
  final int generation;
  final List<String> ancestorAtomIds;

  DiscoveryLineage copyWith({
    DiscoveryOriginType? originType,
    String? parentDiscoveryId,
    MutationAxis? mutationAxis,
    String? sourcePackId,
    int? generation,
    List<String>? ancestorAtomIds,
  }) {
    return DiscoveryLineage(
      originType: originType ?? this.originType,
      parentDiscoveryId: parentDiscoveryId ?? this.parentDiscoveryId,
      mutationAxis: mutationAxis ?? this.mutationAxis,
      sourcePackId: sourcePackId ?? this.sourcePackId,
      generation: generation ?? this.generation,
      ancestorAtomIds: ancestorAtomIds ?? this.ancestorAtomIds,
    );
  }

  @override
  List<Object?> get props => [
    originType,
    parentDiscoveryId,
    mutationAxis,
    sourcePackId,
    generation,
    ancestorAtomIds,
  ];
}
