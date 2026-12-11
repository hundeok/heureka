import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences/app_preferences_repository.dart';
import 'database_provider.dart';

final appPreferencesRepositoryProvider = Provider<AppPreferencesRepository>((
  ref,
) {
  final db = ref.watch(databaseProvider);
  return DriftAppPreferencesRepository(db);
});
