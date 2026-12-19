import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/workout_entity.dart';
import '../../domain/providers/workout_domain_providers.dart';

/// Stream тренировок текущего пользователя (реактивно обновляется)
final userWorkoutsStreamProvider = StreamProvider<List<WorkoutEntity>>((ref) {
  return ref.watch(watchUserWorkoutsUseCaseProvider)();
});

/// Активная тренировка с упражнениями и подходами, если она есть.
final currentWorkoutWithDetailsProvider =
    FutureProvider<WorkoutEntity?>((ref) async {
  final getActiveWorkoutUseCase = ref.watch(getActiveWorkoutUseCaseProvider);
  final getWorkoutWithDetailsUseCase =
      ref.watch(getWorkoutWithDetailsUseCaseProvider);
  final workout = await getActiveWorkoutUseCase();
  if (workout == null) return null;
  return getWorkoutWithDetailsUseCase.loadDetails(workout);
});

/// Future загрузка конкретной тренировки по ID
final getWorkoutByIdProvider = FutureProvider.autoDispose
    .family<WorkoutEntity?, int>((ref, workoutId) async {
  final getWorkoutByIdUseCase = ref.watch(getWorkoutByIdUseCaseProvider);
  return getWorkoutByIdUseCase(workoutId);
});

/// Проверка наличия текущей активной тренировки
final hasOngoingWorkoutProvider = FutureProvider<bool>((ref) async {
  final hasActiveWorkoutUseCase = ref.watch(hasActiveWorkoutUseCaseProvider);
  return hasActiveWorkoutUseCase();
});
