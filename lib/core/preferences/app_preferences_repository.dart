import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../errors/app_failure.dart';

abstract class AppPreferencesRepository {
  Future<String?> getActivePackId();
  Future<void> setActivePackId(String? packId);
  Future<bool> isHapticsEnabled();
  Future<void> setHapticsEnabled(bool enabled);
  Future<bool> isSoundEnabled();
  Future<void> setSoundEnabled(bool enabled);
}

class DriftAppPreferencesRepository implements AppPreferencesRepository {
  DriftAppPreferencesRepository(this._db);

  static const String _keyActivePackId = 'active_pack_id';
  static const String _keyHapticsEnabled = 'haptics_enabled';
  static const String _keySoundEnabled = 'sound_enabled';

  final AppDatabase _db;

  @override
  Future<String?> getActivePackId() => _readString(_keyActivePackId);

  @override
  Future<void> setActivePackId(String? packId) async {
    if (packId == null || packId.trim().isEmpty) {
      await _deleteKey(_keyActivePackId);
      return;
    }
    await _writeString(_keyActivePackId, packId);
  }

  @override
  Future<bool> isHapticsEnabled() async {
    final value = await _readString(_keyHapticsEnabled);
    return value == null ? true : value == 'true';
  }

  @override
  Future<void> setHapticsEnabled(bool enabled) =>
      _writeString(_keyHapticsEnabled, enabled ? 'true' : 'false');

  @override
  Future<bool> isSoundEnabled() async {
    final value = await _readString(_keySoundEnabled);
    return value == null ? true : value == 'true';
  }

  @override
  Future<void> setSoundEnabled(bool enabled) =>
      _writeString(_keySoundEnabled, enabled ? 'true' : 'false');

  Future<String?> _readString(String key) async {
    try {
      final row = await (_db.select(
        _db.appPreferences,
      )..where((tbl) => tbl.key.equals(key))).getSingleOrNull();
      return row?.value;
    } catch (error) {
      throw AppFailure(
        AppFailureCode.database,
        'Preference "$key" could not be read.',
        cause: error,
      );
    }
  }

  Future<void> _writeString(String key, String value) async {
    try {
      await _db
          .into(_db.appPreferences)
          .insert(
            AppPreferencesCompanion.insert(
              key: key,
              value: value,
              updatedAt: Value(DateTime.now()),
            ),
            mode: InsertMode.insertOrReplace,
          );
    } catch (error) {
      throw AppFailure(
        AppFailureCode.database,
        'Preference "$key" could not be saved.',
        cause: error,
      );
    }
  }

  Future<void> _deleteKey(String key) async {
    try {
      await (_db.delete(
        _db.appPreferences,
      )..where((tbl) => tbl.key.equals(key))).go();
    } catch (error) {
      throw AppFailure(
        AppFailureCode.database,
        'Preference "$key" could not be cleared.',
        cause: error,
      );
    }
  }
}
