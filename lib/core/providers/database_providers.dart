import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';

/// Provider для базы данных
/// Создаётся один раз и переиспользуется везде
final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

/// Provider для SharedPreferences
/// Нужен для сохранения флага инициализации БД и других данных
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return SharedPreferences.getInstance();
});
