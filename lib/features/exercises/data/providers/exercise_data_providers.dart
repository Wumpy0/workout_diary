import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/database_providers.dart';
import '../../domain/repositories/exercise_repository.dart';
import '../repositories/exercise_repository_impl.dart';

/// Provider для репозитория упражнений (Data слой)
/// Создаёт экземпляр репозитория с зависимостью от БД
final exerciseRepositoryProvider = Provider<ExerciseRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return ExerciseRepositoryImpl(database: database);
});
