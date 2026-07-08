import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/database_providers.dart';
import '../../domain/repositories/workout_repository.dart';
import '../../domain/repositories/workout_exercise_repository.dart';
import '../../domain/repositories/set_repository.dart';
import '../../../exercises/domain/repositories/exercise_repository.dart';
import '../repositories/workout_repository_impl.dart';
import '../repositories/workout_exercise_repository_impl.dart';
import '../repositories/set_repository_impl.dart';
import '../../../exercises/data/providers/exercise_data_providers.dart' as exerciseProviders;

/// Provider для репозитория тренировок (Data слой)
/// Создаёт экземпляр репозитория с зависимостью от БД
final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return WorkoutRepositoryImpl(database: database);
});

/// Provider для репозитория упражнений в тренировке (Data слой)
/// Создаёт экземпляр репозитория с зависимостью от БД
final workoutExerciseRepositoryProvider = Provider<WorkoutExerciseRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return WorkoutExerciseRepositoryImpl(database: database);
});

/// Provider для репозитория подходов (Data слой)
/// Создаёт экземпляр репозитория с зависимостью от БД
final setRepositoryProvider = Provider<SetRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return SetRepositoryImpl(database: database);
});

/// Provider для репозитория упражнений (Data слой)
/// Получает провайдер из exercises feature
final exerciseRepositoryProvider = Provider<ExerciseRepository>((ref) {
  return ref.watch(exerciseProviders.exerciseRepositoryProvider);
});