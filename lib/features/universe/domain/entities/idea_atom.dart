import 'package:equatable/equatable.dart';

enum IdeaCategory {
  concept,
  desire,
  problem,
  mechanism,
  technology,
  worldview,
  emotion,
  visualMotif,
  medium,
  businessModel,
  constraint,
}

enum AtomRarity { common, rare, legendary }

class IdeaAtom extends Equatable {
  const IdeaAtom({
    required this.id,
    required this.label,
    required this.summary,
    this.labelKo,
    this.summaryKo,
    required this.category,
    required this.sourceName,
    this.sourceUrl,
    required this.tags,
    required this.relatedAtomIds,
    required this.rarity,
    required this.novelty,
  });

  final String id;
  final String label;
  final String summary;
  final String? labelKo;
  final String? summaryKo;
  final IdeaCategory category;
  final String sourceName;
  final String? sourceUrl;
  final List<String> tags;
  final List<String> relatedAtomIds;
  final AtomRarity rarity;
  final double novelty;

  IdeaAtom copyWith({
    String? id,
    String? label,
    String? summary,
    String? labelKo,
    String? summaryKo,
    IdeaCategory? category,
    String? sourceName,
    String? sourceUrl,
    List<String>? tags,
    List<String>? relatedAtomIds,
    AtomRarity? rarity,
    double? novelty,
  }) {
    return IdeaAtom(
      id: id ?? this.id,
      label: label ?? this.label,
      summary: summary ?? this.summary,
      labelKo: labelKo ?? this.labelKo,
      summaryKo: summaryKo ?? this.summaryKo,
      category: category ?? this.category,
      sourceName: sourceName ?? this.sourceName,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      tags: tags ?? this.tags,
      relatedAtomIds: relatedAtomIds ?? this.relatedAtomIds,
      rarity: rarity ?? this.rarity,
      novelty: novelty ?? this.novelty,
    );
  }

  @override
  List<Object?> get props => [
    id,
    label,
    summary,
    labelKo,
    summaryKo,
    category,
    sourceName,
    sourceUrl,
    tags,
    relatedAtomIds,
    rarity,
    novelty,
  ];
}
