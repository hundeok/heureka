import 'package:equatable/equatable.dart';

import 'discovery_lineage.dart';

class Discovery extends Equatable {
  const Discovery({
    required this.id,
    required this.atomIds,
    required this.title,
    required this.pitch,
    required this.whyItWorks,
    this.titleKo,
    this.pitchKo,
    this.whyItWorksKo,
    this.possibleFormsKo = const [],
    required this.tags,
    required this.possibleForms,
    required this.noveltyScore,
    required this.feasibilityScore,
    this.originType = DiscoveryOriginType.curated,
    this.lineage,
    this.mutations = const [],
    this.createdAt,
  });

  final String id;
  final List<String> atomIds;
  final String title;
  final String pitch;
  final String whyItWorks;
  final String? titleKo;
  final String? pitchKo;
  final String? whyItWorksKo;
  final List<String> possibleFormsKo;
  final List<String> tags;
  final List<String> possibleForms;
  final double noveltyScore;
  final double feasibilityScore;
  final DiscoveryOriginType originType;
  final DiscoveryLineage? lineage;
  final List<DiscoveryMutation> mutations;
  final DateTime? createdAt;

  Discovery deriveMutation(DiscoveryMutation mutation) {
    final parentGeneration = lineage?.generation ?? 1;
    final ancestorAtoms = lineage?.ancestorAtomIds.isNotEmpty == true
        ? lineage!.ancestorAtomIds
        : atomIds;
    final childId = '$id::mut::${mutation.axis.name}';
    final noveltyDelta = switch (mutation.axis) {
      MutationAxis.stranger => 0.08,
      MutationAxis.game => 0.04,
      MutationAxis.physical => 0.05,
      MutationAxis.smaller => -0.03,
      MutationAxis.withoutAi => 0.02,
      MutationAxis.soloBuildable => -0.02,
      MutationAxis.social => 0.03,
    };
    final feasibilityDelta = switch (mutation.axis) {
      MutationAxis.smaller => 0.12,
      MutationAxis.soloBuildable => 0.14,
      MutationAxis.withoutAi => 0.08,
      MutationAxis.game => 0.02,
      MutationAxis.social => -0.04,
      MutationAxis.physical => -0.08,
      MutationAxis.stranger => -0.06,
    };
    return Discovery(
      id: childId,
      atomIds: List<String>.unmodifiable(atomIds),
      title: mutation.title,
      pitch: mutation.pitch,
      whyItWorks: mutation.whyItWorks,
      tags: List<String>.unmodifiable(mutation.tags),
      possibleForms: List<String>.unmodifiable(mutation.possibleForms),
      noveltyScore: (noveltyScore + noveltyDelta).clamp(0.05, 0.99),
      feasibilityScore: (feasibilityScore + feasibilityDelta).clamp(0.05, 0.99),
      originType: DiscoveryOriginType.mutated,
      lineage: DiscoveryLineage(
        originType: DiscoveryOriginType.mutated,
        parentDiscoveryId: id,
        mutationAxis: mutation.axis,
        sourcePackId: lineage?.sourcePackId,
        generation: parentGeneration + 1,
        ancestorAtomIds: List<String>.unmodifiable(ancestorAtoms),
      ),
      mutations: mutations
          .where((candidate) => candidate.axis != mutation.axis)
          .toList(growable: false),
    );
  }

  Discovery copyWith({
    String? id,
    List<String>? atomIds,
    String? title,
    String? pitch,
    String? whyItWorks,
    String? titleKo,
    String? pitchKo,
    String? whyItWorksKo,
    List<String>? possibleFormsKo,
    List<String>? tags,
    List<String>? possibleForms,
    double? noveltyScore,
    double? feasibilityScore,
    DiscoveryOriginType? originType,
    DiscoveryLineage? lineage,
    List<DiscoveryMutation>? mutations,
    DateTime? createdAt,
  }) {
    return Discovery(
      id: id ?? this.id,
      atomIds: atomIds ?? this.atomIds,
      title: title ?? this.title,
      pitch: pitch ?? this.pitch,
      whyItWorks: whyItWorks ?? this.whyItWorks,
      titleKo: titleKo ?? this.titleKo,
      pitchKo: pitchKo ?? this.pitchKo,
      whyItWorksKo: whyItWorksKo ?? this.whyItWorksKo,
      possibleFormsKo: possibleFormsKo ?? this.possibleFormsKo,
      tags: tags ?? this.tags,
      possibleForms: possibleForms ?? this.possibleForms,
      noveltyScore: noveltyScore ?? this.noveltyScore,
      feasibilityScore: feasibilityScore ?? this.feasibilityScore,
      originType: originType ?? this.originType,
      lineage: lineage ?? this.lineage,
      mutations: mutations ?? this.mutations,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    atomIds,
    title,
    pitch,
    whyItWorks,
    titleKo,
    pitchKo,
    whyItWorksKo,
    possibleFormsKo,
    tags,
    possibleForms,
    noveltyScore,
    feasibilityScore,
    originType,
    lineage,
    mutations,
    createdAt,
  ];
}
