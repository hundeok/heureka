import 'dart:convert';
import 'package:drift/drift.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/database/app_database.dart';
import '../../../universe/domain/entities/discovery.dart';

import '../../domain/repositories/constellation_repository.dart';

class ConstellationRepositoryImpl implements ConstellationRepository {
  ConstellationRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<void> saveDiscovery(Discovery discovery) async {
    try {
      await _db
          .into(_db.savedDiscoveries)
          .insert(
            SavedDiscoveriesCompanion.insert(
              id: discovery.id,
              atomIdsJson: jsonEncode(discovery.atomIds),
              title: discovery.title,
              pitch: discovery.pitch,
              whyItWorks: discovery.whyItWorks,
              tagsJson: jsonEncode(discovery.tags),
              possibleFormsJson: jsonEncode(discovery.possibleForms),
              noveltyScore: discovery.noveltyScore,
              feasibilityScore: discovery.feasibilityScore,
            ),
            mode: InsertMode.insertOrReplace,
          );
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
      final rows = await _db.select(_db.savedDiscoveries).get();
      return rows.map((row) {
        return Discovery(
          id: row.id,
          atomIds: List<String>.from(jsonDecode(row.atomIdsJson)),
          title: row.title,
          pitch: row.pitch,
          whyItWorks: row.whyItWorks,
          tags: List<String>.from(jsonDecode(row.tagsJson)),
          possibleForms: List<String>.from(jsonDecode(row.possibleFormsJson)),
          noveltyScore: row.noveltyScore,
          feasibilityScore: row.feasibilityScore,
        );
      }).toList();
    } catch (error) {
      throw AppFailure(
        AppFailureCode.database,
        'Saved discoveries could not be loaded.',
        cause: error,
      );
    }
  }
}
