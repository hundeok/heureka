import 'package:equatable/equatable.dart';


class Discovery extends Equatable {
  const Discovery({
    required this.id,
    required this.atomIds,
    required this.title,
    required this.pitch,
    required this.whyItWorks,
    required this.tags,
    required this.possibleForms,
    required this.noveltyScore,
    required this.feasibilityScore,
  });

  final String id;
  final List<String> atomIds;
  final String title;
  final String pitch;
  final String whyItWorks;
  final List<String> tags;
  final List<String> possibleForms;
  final double noveltyScore;
  final double feasibilityScore;

  Discovery copyWith({
    String? id,
    List<String>? atomIds,
    String? title,
    String? pitch,
    String? whyItWorks,
    List<String>? tags,
    List<String>? possibleForms,
    double? noveltyScore,
    double? feasibilityScore,
  }) {
    return Discovery(
      id: id ?? this.id,
      atomIds: atomIds ?? this.atomIds,
      title: title ?? this.title,
      pitch: pitch ?? this.pitch,
      whyItWorks: whyItWorks ?? this.whyItWorks,
      tags: tags ?? this.tags,
      possibleForms: possibleForms ?? this.possibleForms,
      noveltyScore: noveltyScore ?? this.noveltyScore,
      feasibilityScore: feasibilityScore ?? this.feasibilityScore,
    );
  }

  @override
  List<Object?> get props => [
        id,
        atomIds,
        title,
        pitch,
        whyItWorks,
        tags,
        possibleForms,
        noveltyScore,
        feasibilityScore,
      ];
}
