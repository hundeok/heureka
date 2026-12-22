import 'dart:convert';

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
  Future<Set<String>> getActiveEventIds();
  Future<void> setActiveEventIds(Set<String> eventIds);
  Future<Set<String>> getDismissedEventIds();
  Future<void> setDismissedEventIds(Set<String> eventIds);
  Future<String?> getTasteSnapshotJson();
  Future<void> saveTasteSnapshotJson(String? snapshotJson);
  Future<bool> hasCompletedOnboarding();
  Future<void> setOnboardingCompleted(bool completed);
  Future<String?> getLocaleCode();
  Future<void> setLocaleCode(String? localeCode);
}

class DriftAppPreferencesRepository implements AppPreferencesRepository {
  DriftAppPreferencesRepository(this._db);

  static const String _keyActivePackId = 'active_pack_id';
  static const String _keyHapticsEnabled = 'haptics_enabled';
  static const String _keySoundEnabled = 'sound_enabled';
  static const String _keyActiveEventIds = 'active_event_ids';
  static const String _keyDismissedEventIds = 'dismissed_event_ids_v1';
  static const String _keyTasteSnapshot = 'taste_snapshot_v1';
  static const String _keyOnboardingCompleted = 'onboarding_completed_v1';
  static const String _keyLocaleCode = 'locale_code_v1';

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

  @override
  Future<Set<String>> getActiveEventIds() async {
    final raw = await _readString(_keyActiveEventIds);
    if (raw == null || raw.trim().isEmpty) return const {};
    try {
      final Object? decoded = json.decode(raw);
      if (decoded is! List) return const {};
      return Set<String>.unmodifiable(
        decoded.whereType<String>().where((id) => id.trim().isNotEmpty),
      );
    } catch (_) {
      return const {};
    }
  }

  @override
  Future<void> setActiveEventIds(Set<String> eventIds) async {
    if (eventIds.isEmpty) {
      await _deleteKey(_keyActiveEventIds);
      return;
    }
    final sorted = eventIds.toList()..sort();
    await _writeString(_keyActiveEventIds, json.encode(sorted));
  }

  @override
  Future<Set<String>> getDismissedEventIds() async {
    final raw = await _readString(_keyDismissedEventIds);
    if (raw == null || raw.trim().isEmpty) return const {};
    try {
      final Object? decoded = json.decode(raw);
      if (decoded is! List) return const {};
      return Set<String>.unmodifiable(
        decoded.whereType<String>().where((id) => id.trim().isNotEmpty),
      );
    } catch (_) {
      return const {};
    }
  }

  @override
  Future<void> setDismissedEventIds(Set<String> eventIds) async {
    if (eventIds.isEmpty) {
      await _deleteKey(_keyDismissedEventIds);
      return;
    }
    final sorted = eventIds.toList()..sort();
    await _writeString(_keyDismissedEventIds, json.encode(sorted));
  }

  @override
  Future<String?> getTasteSnapshotJson() => _readString(_keyTasteSnapshot);

  @override
  Future<void> saveTasteSnapshotJson(String? snapshotJson) async {
    if (snapshotJson == null || snapshotJson.trim().isEmpty) {
      await _deleteKey(_keyTasteSnapshot);
      return;
    }
    await _writeString(_keyTasteSnapshot, snapshotJson);
  }

  @override
  Future<bool> hasCompletedOnboarding() async {
    final value = await _readString(_keyOnboardingCompleted);
    return value == 'true';
  }

  @override
  Future<void> setOnboardingCompleted(bool completed) =>
      _writeString(_keyOnboardingCompleted, completed ? 'true' : 'false');

  @override
  Future<String?> getLocaleCode() => _readString(_keyLocaleCode);

  @override
  Future<void> setLocaleCode(String? localeCode) async {
    if (localeCode == null || localeCode.trim().isEmpty) {
      await _deleteKey(_keyLocaleCode);
      return;
    }
    await _writeString(_keyLocaleCode, localeCode.trim().toLowerCase());
  }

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
