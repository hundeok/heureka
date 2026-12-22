import 'package:equatable/equatable.dart';

import 'world_event.dart';

enum PackKind { core, theme, daily, event }

class PackManifestEntry extends Equatable {
  const PackManifestEntry({
    required this.id,
    required this.name,
    required this.description,
    required this.version,
    required this.schemaVersion,
    required this.kind,
    required this.assetPath,
    this.atomCount,
    this.edgeCount,
    this.discoveryCount,
    this.remoteUrl,
    this.etag,
    this.checksumSha256,
    this.targetBasePackId,
    this.publishedAt,
  });

  final String id;
  final String name;
  final String description;
  final String version;
  final int schemaVersion;
  final PackKind kind;
  final String assetPath;
  final int? atomCount;
  final int? edgeCount;
  final int? discoveryCount;
  final String? remoteUrl;
  final String? etag;
  final String? checksumSha256;
  final String? targetBasePackId;
  final DateTime? publishedAt;

  bool get isDeltaPack => kind == PackKind.daily || kind == PackKind.event;
  bool get hasRemoteSource => remoteUrl != null && remoteUrl!.trim().isNotEmpty;

  PackManifestEntry copyWith({
    String? id,
    String? name,
    String? description,
    String? version,
    int? schemaVersion,
    PackKind? kind,
    String? assetPath,
    int? atomCount,
    int? edgeCount,
    int? discoveryCount,
    String? remoteUrl,
    String? etag,
    String? checksumSha256,
    String? targetBasePackId,
    DateTime? publishedAt,
  }) {
    return PackManifestEntry(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      version: version ?? this.version,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      kind: kind ?? this.kind,
      assetPath: assetPath ?? this.assetPath,
      atomCount: atomCount ?? this.atomCount,
      edgeCount: edgeCount ?? this.edgeCount,
      discoveryCount: discoveryCount ?? this.discoveryCount,
      remoteUrl: remoteUrl ?? this.remoteUrl,
      etag: etag ?? this.etag,
      checksumSha256: checksumSha256 ?? this.checksumSha256,
      targetBasePackId: targetBasePackId ?? this.targetBasePackId,
      publishedAt: publishedAt ?? this.publishedAt,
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
    assetPath,
    atomCount,
    edgeCount,
    discoveryCount,
    remoteUrl,
    etag,
    checksumSha256,
    targetBasePackId,
    publishedAt,
  ];
}

class PackManifest extends Equatable {
  const PackManifest({
    required this.manifestVersion,
    required this.defaultPackId,
    required this.packs,
    this.events = const [],
  });

  final int manifestVersion;
  final String defaultPackId;
  final List<PackManifestEntry> packs;
  final List<WorldEvent> events;

  PackManifestEntry? entryById(String id) {
    for (final pack in packs) {
      if (pack.id == id) return pack;
    }
    return null;
  }

  WorldEvent? eventById(String id) {
    for (final event in events) {
      if (event.id == id) return event;
    }
    return null;
  }

  /// Returns the newest `dailyDrop` World Event (descending by `startsAt` / `id`).
  WorldEvent? get latestDailyEvent {
    final dailies = events
        .where((e) => e.kind == WorldEventKind.dailyDrop)
        .toList(growable: false);
    if (dailies.isEmpty) return null;
    dailies.sort(_compareEventsNewestFirst);
    return dailies.first;
  }

  /// Deterministic display ordering: newest `dailyDrop` signals first, then
  /// curated World Events in manifest order.
  List<WorldEvent> get sortedEvents {
    final dailies =
        events
            .where((e) => e.kind == WorldEventKind.dailyDrop)
            .toList(growable: false)
          ..sort(_compareEventsNewestFirst);
    final curated = events
        .where((e) => e.kind != WorldEventKind.dailyDrop)
        .toList(growable: false);
    return [...dailies, ...curated];
  }

  static int _compareEventsNewestFirst(WorldEvent a, WorldEvent b) {
    final aTime = a.startsAt;
    final bTime = b.startsAt;
    if (aTime != null && bTime != null) {
      final cmp = bTime.compareTo(aTime);
      if (cmp != 0) return cmp;
    }
    return b.id.compareTo(a.id);
  }

  PackManifestEntry get defaultEntry {
    final entry = entryById(defaultPackId);
    if (entry == null) {
      throw StateError(
        'Default pack "$defaultPackId" was not found in manifest.',
      );
    }
    return entry;
  }

  PackManifest copyWith({
    int? manifestVersion,
    String? defaultPackId,
    List<PackManifestEntry>? packs,
    List<WorldEvent>? events,
  }) {
    return PackManifest(
      manifestVersion: manifestVersion ?? this.manifestVersion,
      defaultPackId: defaultPackId ?? this.defaultPackId,
      packs: packs ?? this.packs,
      events: events ?? this.events,
    );
  }

  @override
  List<Object?> get props => [manifestVersion, defaultPackId, packs, events];
}
