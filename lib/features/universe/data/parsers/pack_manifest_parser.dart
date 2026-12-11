import '../../domain/entities/pack_manifest.dart';
import 'json_validation_helpers.dart';

class PackManifestParser {
  const PackManifestParser();

  static const int maxSupportedManifestVersion = 1;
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
          assetPath: JsonValidation.requireNonEmpty(entry, 'assetPath'),
          atomCount: JsonValidation.optionalNonNegativeInt(entry, 'atomCount'),
          edgeCount: JsonValidation.optionalNonNegativeInt(entry, 'edgeCount'),
          discoveryCount: JsonValidation.optionalNonNegativeInt(
            entry,
            'discoveryCount',
          ),
        ),
      );
    }

    if (!packIds.contains(defaultPackId)) {
      JsonValidation.invalid(
        'Manifest defaultPackId "$defaultPackId" does not match any listed pack.',
      );
    }

    return PackManifest(
      manifestVersion: manifestVersion,
      defaultPackId: defaultPackId,
      packs: List<PackManifestEntry>.unmodifiable(entries),
    );
  }
}
