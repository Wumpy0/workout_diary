import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/database_providers.dart';
import '../../data/models/workout_model.dart';
import '../../data/repositories/workout_repository.dart';
import '../../domain/usecases/workout_usecases.dart';

/// Provider для репозитория тренировок
final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return WorkoutRepository(database: database);
});

/// Provider для Use Cases тренировок
final workoutUseCasesProvider = Provider<WorkoutUseCases>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return WorkoutUseCases(workoutRepository: workoutRepo);
});

/// Provider для ID текущего пользователя
/// По умолчанию используется ID 1 (можно расширить для автентификации)
final userIdProvider = StateProvider<int>((ref) {
  return 1; // Заглушка, позже можно интегрировать Firebase Auth
});

/// Stream тренировок текущего пользователя (реактивно обновляется)
final userWorkoutsStreamProvider = StreamProvider<List<WorkoutModel>>((ref) {
  final userId = ref.watch(userIdProvider);
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return workoutRepo.watchWorkoutsByUserId(userId);
});

/// Текущая активная тренировка (если есть)
final currentWorkoutProvider = FutureProvider<WorkoutModel?>((ref) async {
  final userId = ref.watch(userIdProvider);
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return workoutRepo.getCurrentWorkout(userId);
});

/// Future загрузка конкретной тренировки по ID
final getWorkoutByIdProvider = FutureProvider
    .autoDispose
    .family<WorkoutModel?, int>((ref, workoutId) async {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return workoutRepo.getWorkoutById(workoutId);
});

/// Проверка наличия текущей активной тренировки
final hasOngoingWorkoutProvider = FutureProvider<bool>((ref) async {
  final userId = ref.watch(userIdProvider);
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return workoutRepo.hasOngoingWorkout(userId);
});
