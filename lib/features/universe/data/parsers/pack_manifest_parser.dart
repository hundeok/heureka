import '../../domain/entities/pack_manifest.dart';
import '../../domain/entities/world_event.dart';
import 'json_validation_helpers.dart';

class PackManifestParser {
  const PackManifestParser();

  static const int maxSupportedManifestVersion = 2;
  static const int maxSupportedPackSchemaVersion = 2;

  PackManifest parse(Object? decoded) {
    final data = JsonValidation.requireMap(decoded, 'manifest root');
    final manifestVersion = JsonValidation.requireIntInRange(
      data,
      'manifestVersion',
      1,
      maxSupportedManifestVersion,
    );
    final defaultPackId = JsonValidation.requireNonEmpty(data, 'defaultPackId');
    final rawPacks = JsonValidation.requireList(data, 'packs');
    if (rawPacks.isEmpty) {
      JsonValidation.invalid('Manifest must declare at least one pack.');
    }

    final packIds = <String>{};
    final entries = <PackManifestEntry>[];
    for (final raw in rawPacks) {
      final entry = JsonValidation.requireMap(raw, 'manifest pack entry');
      final id = JsonValidation.requireNonEmpty(entry, 'id');
      if (!packIds.add(id)) {
        JsonValidation.invalid('Duplicate manifest pack ID: $id.');
      }
      final assetPath = JsonValidation.optionalString(entry, 'assetPath') ?? '';
      final remoteUrl = JsonValidation.optionalString(entry, 'remoteUrl');
      if (assetPath.trim().isEmpty &&
          (remoteUrl == null || remoteUrl.trim().isEmpty)) {
        JsonValidation.invalid(
          'Manifest pack "$id" must specify assetPath or remoteUrl.',
        );
      }

      entries.add(
        PackManifestEntry(
          id: id,
          name: JsonValidation.requireNonEmpty(entry, 'name'),
          description: JsonValidation.requireNonEmpty(entry, 'description'),
          version: JsonValidation.requireNonEmpty(entry, 'version'),
          schemaVersion: JsonValidation.requireIntInRange(
            entry,
            'schemaVersion',
            1,
            maxSupportedPackSchemaVersion,
          ),
          kind: JsonValidation.requireEnum(PackKind.values, entry, 'kind'),
          assetPath: assetPath,
          atomCount: JsonValidation.optionalNonNegativeInt(entry, 'atomCount'),
          edgeCount: JsonValidation.optionalNonNegativeInt(entry, 'edgeCount'),
          discoveryCount: JsonValidation.optionalNonNegativeInt(
            entry,
            'discoveryCount',
          ),
          remoteUrl: remoteUrl,
          etag: JsonValidation.optionalString(entry, 'etag'),
          checksumSha256: JsonValidation.optionalString(
            entry,
            'checksumSha256',
          ),
          targetBasePackId: JsonValidation.optionalString(
            entry,
            'targetBasePackId',
          ),
          publishedAt: JsonValidation.optionalDateTime(entry, 'publishedAt'),
        ),
      );
    }

    if (!packIds.contains(defaultPackId)) {
      JsonValidation.invalid(
        'Manifest defaultPackId "$defaultPackId" does not match any listed pack.',
      );
    }

    final events = <WorldEvent>[];
    if (data.containsKey('events') && data['events'] != null) {
      final rawEvents = JsonValidation.requireList(data, 'events');
      final eventIds = <String>{};
      for (final raw in rawEvents) {
        final ev = JsonValidation.requireMap(raw, 'manifest world event');
        final id = JsonValidation.requireNonEmpty(ev, 'id');
        if (!eventIds.add(id)) {
          JsonValidation.invalid('Duplicate world event ID: $id.');
        }
        final packId = JsonValidation.requireNonEmpty(ev, 'packId');
        if (!packIds.contains(packId)) {
          JsonValidation.invalid(
            'World event "$id" references unknown packId "$packId".',
          );
        }
        events.add(
          WorldEvent(
            id: id,
            title: JsonValidation.requireNonEmpty(ev, 'title'),
            subtitle: JsonValidation.requireNonEmpty(ev, 'subtitle'),
            packId: packId,
            kind: JsonValidation.requireEnum(WorldEventKind.values, ev, 'kind'),
            startsAt: JsonValidation.optionalDateTime(ev, 'startsAt'),
            endsAt: JsonValidation.optionalDateTime(ev, 'endsAt'),
          ),
        );
      }
    }

    return PackManifest(
      manifestVersion: manifestVersion,
      defaultPackId: defaultPackId,
      packs: List<PackManifestEntry>.unmodifiable(entries),
      events: List<WorldEvent>.unmodifiable(events),
    );
  }
}
