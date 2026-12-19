import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/database_providers.dart';
import '../../domain/repositories/set_repository.dart';
import '../repositories/set_repository_impl.dart';

/// Provider для репозитория подходов (Data слой)
/// Создаёт экземпляр репозитория с зависимостью от БД
final setRepositoryProvider = Provider<SetRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return SetRepositoryImpl(database: database);
});
