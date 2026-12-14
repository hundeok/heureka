import 'package:equatable/equatable.dart';

enum WorldEventKind { museumNight, futureSignal, deepTime, chaos, dailyDrop }

/// Represents a Blueprint §12 Living World event or daily drop that layers
/// curated delta atoms and sparks onto the active universe without replacing it.
class WorldEvent extends Equatable {
  const WorldEvent({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.packId,
    required this.kind,
    this.startsAt,
    this.endsAt,
  });

  final String id;
  final String title;
  final String subtitle;
  final String packId;
  final WorldEventKind kind;
  final DateTime? startsAt;
  final DateTime? endsAt;

  bool isActiveAt(DateTime now) {
    if (startsAt != null && now.isBefore(startsAt!)) return false;
    if (endsAt != null && now.isAfter(endsAt!)) return false;
    return true;
  }

  WorldEvent copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? packId,
    WorldEventKind? kind,
    DateTime? startsAt,
    DateTime? endsAt,
  }) {
    return WorldEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      packId: packId ?? this.packId,
      kind: kind ?? this.kind,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    subtitle,
    packId,
    kind,
    startsAt,
    endsAt,
  ];
}
