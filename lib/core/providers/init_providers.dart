import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database_providers.dart';

/// Проверка инициализации приложения (БД)
/// Срабатывает при запуске приложения
final appInitializationProvider = FutureProvider<void>((ref) async {
  // БД инициализируется при первом обращении через databaseProvider
  ref.watch(databaseProvider);
});
