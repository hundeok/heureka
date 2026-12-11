import '../../../../core/errors/app_failure.dart';

abstract final class JsonValidation {
  static Never invalid(String message) =>
      throw AppFailure(AppFailureCode.invalidPack, message);

  static Map<String, Object?> requireMap(Object? value, String name) {
    if (value is! Map) invalid('$name must be an object.');
    final result = <String, Object?>{};
    for (final entry in value.entries) {
      final key = entry.key;
      if (key is! String) invalid('$name keys must be strings.');
      result[key] = entry.value;
    }
    return result;
  }

  static List<Object?> requireList(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is! List) invalid('$key must be a list.');
    return List<Object?>.from(value);
  }

  static String requireString(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is! String) invalid('$key must be a string.');
    return value;
  }

  static String requireNonEmpty(Map<String, Object?> map, String key) {
    final value = requireString(map, key);
    if (value.trim().isEmpty) invalid('$key must not be empty.');
    return value;
  }

  static String? optionalString(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is! String) invalid('$key must be a string when present.');
    return value;
  }

  static int requireIntInRange(
    Map<String, Object?> map,
    String key,
    int min,
    int max,
  ) {
    final value = map[key];
    if (value is! int || value < min || value > max) {
      invalid('$key must be an integer between $min and $max.');
    }
    return value;
  }

  static int? optionalNonNegativeInt(Map<String, Object?> map, String key) {
    if (!map.containsKey(key) || map[key] == null) return null;
    final value = map[key];
    if (value is! int || value < 0) {
      invalid('$key must be a non-negative integer.');
    }
    return value;
  }

  static DateTime? optionalDateTime(Map<String, Object?> map, String key) {
    if (!map.containsKey(key) || map[key] == null) return null;
    final raw = requireNonEmpty(map, key);
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) invalid('$key must be a valid ISO-8601 timestamp.');
    return parsed;
  }

  static List<String> requireStringList(Map<String, Object?> map, String key) {
    final raw = requireList(map, key);
    final result = <String>[];
    for (final item in raw) {
      if (item is! String) invalid('$key must contain only strings.');
      result.add(item);
    }
    return result;
  }

  static double requireScore(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is! num) invalid('$key must be numeric.');
    final score = value.toDouble();
    if (!score.isFinite || score < 0 || score > 1) {
      invalid('$key must be between 0 and 1.');
    }
    return score;
  }

  static T requireEnum<T extends Enum>(
    List<T> values,
    Map<String, Object?> map,
    String key,
  ) {
    final name = requireString(map, key);
    for (final value in values) {
      if (value.name == name) return value;
    }
    invalid('Invalid $key: $name.');
  }
}
