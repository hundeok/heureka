import 'package:equatable/equatable.dart';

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
  ];
}

class PackManifest extends Equatable {
  const PackManifest({
    required this.manifestVersion,
    required this.defaultPackId,
    required this.packs,
  });

  final int manifestVersion;
  final String defaultPackId;
  final List<PackManifestEntry> packs;

  PackManifestEntry? entryById(String id) {
    for (final pack in packs) {
      if (pack.id == id) return pack;
    }
    return null;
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
  }) {
    return PackManifest(
      manifestVersion: manifestVersion ?? this.manifestVersion,
      defaultPackId: defaultPackId ?? this.defaultPackId,
      packs: packs ?? this.packs,
    );
  }

  @override
  List<Object?> get props => [manifestVersion, defaultPackId, packs];
}
