import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart' as db;
import '../../../../core/errors/app_failure.dart';
import '../../../universe/domain/entities/discovery.dart';
import '../../../universe/domain/entities/discovery_lineage.dart';
import '../../../universe/domain/entities/idea_atom.dart';
import '../../domain/repositories/constellation_repository.dart';

class ConstellationRepositoryImpl implements ConstellationRepository {
  ConstellationRepositoryImpl(this._db);

  final db.AppDatabase _db;

  @override
  Future<void> saveDiscovery(Discovery discovery) async {
    try {
      await _db.transaction(() async {
        await _db
            .into(_db.savedDiscoveries)
            .insert(
              db.SavedDiscoveriesCompanion.insert(
                id: discovery.id,
                atomIdsJson: jsonEncode(discovery.atomIds),
                title: discovery.title,
                pitch: discovery.pitch,
                whyItWorks: discovery.whyItWorks,
                tagsJson: jsonEncode(discovery.tags),
                possibleFormsJson: jsonEncode(discovery.possibleForms),
                noveltyScore: discovery.noveltyScore,
                feasibilityScore: discovery.feasibilityScore,
                createdAt: discovery.createdAt != null
                    ? Value(discovery.createdAt!)
                    : const Value.absent(),
                originType: Value(discovery.originType.name),
                sourcePackId: Value(discovery.lineage?.sourcePackId),
                mutationsJson: Value(
                  jsonEncode(discovery.mutations.map(_encodeMutation).toList()),
                ),
              ),
              mode: InsertMode.insertOrReplace,
            );

        final lineage = discovery.lineage;
        if (lineage != null) {
          await _db
              .into(_db.discoveryLineages)
              .insert(
                db.DiscoveryLineagesCompanion.insert(
                  discoveryId: discovery.id,
                  parentDiscoveryId: Value(lineage.parentDiscoveryId),
                  originType: lineage.originType.name,
                  mutationAxis: Value(lineage.mutationAxis?.name),
                  sourcePackId: Value(lineage.sourcePackId),
                  generation: Value(lineage.generation),
                  ancestorAtomIdsJson: Value(
                    jsonEncode(lineage.ancestorAtomIds),
                  ),
                ),
                mode: InsertMode.insertOrReplace,
              );
        } else {
          await (_db.delete(
            _db.discoveryLineages,
          )..where((tbl) => tbl.discoveryId.equals(discovery.id))).go();
        }
      });
    } catch (error) {
      throw AppFailure(
        AppFailureCode.database,
        'The discovery could not be saved.',
        cause: error,
      );
    }
  }

  @override
  Future<List<Discovery>> getSavedDiscoveries() async {
    try {
      final rows =
          await (_db.select(_db.savedDiscoveries)..orderBy([
                (tbl) => OrderingTerm.desc(tbl.createdAt),
                (tbl) => OrderingTerm.asc(tbl.id),
              ]))
              .get();
      final lineageRows = await _db.select(_db.discoveryLineages).get();
      final lineageById = {
        for (final row in lineageRows) row.discoveryId: _decodeLineage(row),
      };

      return rows
          .map((row) => _mapDiscoveryRow(row, lineageById[row.id]))
          .toList(growable: false);
    } catch (error) {
      throw AppFailure(
        AppFailureCode.database,
        'Saved discoveries could not be loaded.',
        cause: error,
      );
    }
  }

  @override
  Future<Discovery?> getDiscoveryById(String discoveryId) async {
    try {
      final row = await (_db.select(
        _db.savedDiscoveries,
      )..where((tbl) => tbl.id.equals(discoveryId))).getSingleOrNull();
      if (row == null) return null;
      final lineageRow = await (_db.select(
        _db.discoveryLineages,
      )..where((tbl) => tbl.discoveryId.equals(discoveryId))).getSingleOrNull();
      return _mapDiscoveryRow(
        row,
        lineageRow == null ? null : _decodeLineage(lineageRow),
      );
    } catch (error) {
      throw AppFailure(
        AppFailureCode.database,
        'The requested discovery could not be loaded.',
        cause: error,
      );
    }
  }

  @override
  Future<void> deleteDiscovery(String discoveryId) async {
    try {
      await _db.transaction(() async {
        await (_db.delete(
          _db.discoveryLineages,
        )..where((tbl) => tbl.discoveryId.equals(discoveryId))).go();
        await (_db.delete(
          _db.savedDiscoveries,
        )..where((tbl) => tbl.id.equals(discoveryId))).go();
      });
    } catch (error) {
      throw AppFailure(
        AppFailureCode.database,
        'The discovery could not be deleted.',
        cause: error,
      );
    }
  }

  @override
  Future<List<DiscoveryLineage>> getLineageChain(String discoveryId) async {
    try {
      final rows = await _db.select(_db.discoveryLineages).get();
      final byId = {for (final row in rows) row.discoveryId: row};
      final chain = <DiscoveryLineage>[];
      final visited = <String>{};
      String? cursor = discoveryId;
      while (cursor != null && visited.add(cursor)) {
        final row = byId[cursor];
        if (row == null) break;
        chain.add(_decodeLineage(row));
        cursor = row.parentDiscoveryId;
      }
      return chain.reversed.toList(growable: false);
    } catch (error) {
      throw AppFailure(
        AppFailureCode.database,
        'Discovery lineage could not be loaded.',
        cause: error,
      );
    }
  }

  @override
  Future<List<Discovery>> getLineageFamily(String discoveryId) async {
    try {
      final allSaved = await getSavedDiscoveries();
      if (allSaved.isEmpty) return const [];
      final byId = {for (final d in allSaved) d.id: d};
      if (!byId.containsKey(discoveryId)) return const [];

      // Walk up to the highest saved ancestor in this family.
      var rootId = discoveryId;
      final seenUp = <String>{rootId};
      while (true) {
        final parentId = byId[rootId]?.lineage?.parentDiscoveryId;
        if (parentId == null ||
            !byId.containsKey(parentId) ||
            !seenUp.add(parentId)) {
          break;
        }
        rootId = parentId;
      }

      // Build parent -> children map and BFS downwards from rootId.
      final childrenByParent = <String, List<String>>{};
      for (final d in allSaved) {
        final parentId = d.lineage?.parentDiscoveryId;
        if (parentId != null && byId.containsKey(parentId)) {
          childrenByParent.putIfAbsent(parentId, () => []).add(d.id);
        }
      }

      final family = <Discovery>[];
      final visited = <String>{rootId};
      final queue = <String>[rootId];
      while (queue.isNotEmpty) {
        final currentId = queue.removeAt(0);
        final current = byId[currentId];
        if (current != null) family.add(current);
        for (final childId in childrenByParent[currentId] ?? const <String>[]) {
          if (visited.add(childId)) queue.add(childId);
        }
      }

      family.sort((a, b) {
        final genA = a.lineage?.generation ?? 1;
        final genB = b.lineage?.generation ?? 1;
        final genCmp = genA.compareTo(genB);
        if (genCmp != 0) return genCmp;
        return a.id.compareTo(b.id);
      });
      return List<Discovery>.unmodifiable(family);
    } catch (error) {
      throw AppFailure(
        AppFailureCode.database,
        'Discovery lineage family could not be loaded.',
        cause: error,
      );
    }
  }

  @override
  Future<void> saveAtom(IdeaAtom atom) async {
    try {
      await _db
          .into(_db.savedAtoms)
          .insert(
            db.SavedAtomsCompanion.insert(
              id: atom.id,
              label: atom.label,
              summary: atom.summary,
              category: atom.category.name,
              rarity: atom.rarity.name,
            ),
            mode: InsertMode.insertOrReplace,
          );
    } catch (error) {
      throw AppFailure(
        AppFailureCode.database,
        'The atom could not be saved.',
        cause: error,
      );
    }
  }

  @override
  Future<List<IdeaAtom>> getSavedAtoms() async {
    try {
      final rows = await (_db.select(
        _db.savedAtoms,
      )..orderBy([(tbl) => OrderingTerm.asc(tbl.label)])).get();
      return rows
          .map(
            (row) => IdeaAtom(
              id: row.id,
              label: row.label,
              summary: row.summary,
              category: _parseCategory(row.category),
              sourceName: 'Saved Orbit',
              tags: const [],
              relatedAtomIds: const [],
              rarity: _parseRarity(row.rarity),
              novelty: 0.5,
            ),
          )
          .toList(growable: false);
    } catch (error) {
      throw AppFailure(
        AppFailureCode.database,
        'Saved atoms could not be loaded.',
        cause: error,
      );
    }
  }

  @override
  Future<void> deleteAtom(String atomId) async {
    try {
      await (_db.delete(
        _db.savedAtoms,
      )..where((tbl) => tbl.id.equals(atomId))).go();
    } catch (error) {
      throw AppFailure(
        AppFailureCode.database,
        'The saved atom could not be removed.',
        cause: error,
      );
    }
  }

  @override
  Future<bool> isAtomSaved(String atomId) async {
    try {
      final row = await (_db.select(
        _db.savedAtoms,
      )..where((tbl) => tbl.id.equals(atomId))).getSingleOrNull();
      return row != null;
    } catch (error) {
      throw AppFailure(
        AppFailureCode.database,
        'Saved atom status could not be checked.',
        cause: error,
      );
    }
  }

  Discovery _mapDiscoveryRow(db.SavedDiscovery row, DiscoveryLineage? lineage) {
    return Discovery(
      id: row.id,
      atomIds: _decodeStringList(row.atomIdsJson),
      title: row.title,
      pitch: row.pitch,
      whyItWorks: row.whyItWorks,
      tags: _decodeStringList(row.tagsJson),
      possibleForms: _decodeStringList(row.possibleFormsJson),
      noveltyScore: row.noveltyScore,
      feasibilityScore: row.feasibilityScore,
      originType: _parseOriginType(row.originType),
      lineage: lineage,
      mutations: _decodeMutations(row.mutationsJson),
      createdAt: row.createdAt,
    );
  }

  DiscoveryLineage _decodeLineage(db.DiscoveryLineage row) {
    return DiscoveryLineage(
      originType: _parseOriginType(row.originType),
      parentDiscoveryId: row.parentDiscoveryId,
      mutationAxis: row.mutationAxis == null
          ? null
          : _parseMutationAxis(row.mutationAxis!),
      sourcePackId: row.sourcePackId,
      generation: row.generation,
      ancestorAtomIds: _decodeStringList(row.ancestorAtomIdsJson),
    );
  }

  Map<String, Object?> _encodeMutation(DiscoveryMutation mutation) => {
    'axis': mutation.axis.name,
    'label': mutation.label,
    'title': mutation.title,
    'pitch': mutation.pitch,
    'whyItWorks': mutation.whyItWorks,
    'possibleForms': mutation.possibleForms,
    'tags': mutation.tags,
  };

  List<String> _decodeStringList(String rawJson) {
    try {
      final Object? decoded = jsonDecode(rawJson);
      if (decoded is! List) return const [];
      return decoded.whereType<String>().toList(growable: false);
    } on FormatException {
      return const [];
    }
  }

  List<DiscoveryMutation> _decodeMutations(String rawJson) {
    try {
      final Object? decoded = jsonDecode(rawJson);
      if (decoded is! List) return const [];
      final mutations = <DiscoveryMutation>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final axis = item['axis'];
        final label = item['label'];
        final title = item['title'];
        final pitch = item['pitch'];
        final whyItWorks = item['whyItWorks'];
        final formsRaw = item['possibleForms'];
        final tagsRaw = item['tags'];
        if (axis is! String ||
            label is! String ||
            title is! String ||
            pitch is! String ||
            whyItWorks is! String ||
            formsRaw is! List ||
            tagsRaw is! List) {
          continue;
        }
        mutations.add(
          DiscoveryMutation(
            axis: _parseMutationAxis(axis),
            label: label,
            title: title,
            pitch: pitch,
            whyItWorks: whyItWorks,
            possibleForms: formsRaw.whereType<String>().toList(growable: false),
            tags: tagsRaw.whereType<String>().toList(growable: false),
          ),
        );
      }
      return List<DiscoveryMutation>.unmodifiable(mutations);
    } on FormatException {
      return const [];
    }
  }

  DiscoveryOriginType _parseOriginType(String value) {
    for (final candidate in DiscoveryOriginType.values) {
      if (candidate.name == value) return candidate;
    }
    return DiscoveryOriginType.curated;
  }

  MutationAxis _parseMutationAxis(String value) {
    for (final candidate in MutationAxis.values) {
      if (candidate.name == value) return candidate;
    }
    return MutationAxis.smaller;
  }

  IdeaCategory _parseCategory(String value) {
    for (final candidate in IdeaCategory.values) {
      if (candidate.name == value) return candidate;
    }
    return IdeaCategory.concept;
  }

  AtomRarity _parseRarity(String value) {
    for (final candidate in AtomRarity.values) {
      if (candidate.name == value) return candidate;
    }
    return AtomRarity.common;
  }
}
