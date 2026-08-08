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

enum AtomRarity {
  common,
  rare,
  legendary,
}

class IdeaAtom extends Equatable {
  const IdeaAtom({
    required this.id,
    required this.label,
    required this.summary,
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
        category,
        sourceName,
        sourceUrl,
        tags,
        relatedAtomIds,
        rarity,
        novelty,
      ];
}
