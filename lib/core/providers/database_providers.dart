import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';

/// Provider для базы данных
/// Создаётся один раз и переиспользуется везде
final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});
