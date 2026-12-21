import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/workout_entity.dart';
import '../../domain/providers/workout_domain_providers.dart';

/// Stream тренировок текущего пользователя (реактивно обновляется)
final userWorkoutsStreamProvider = StreamProvider<List<WorkoutEntity>>((ref) {
  return ref.watch(watchUserWorkoutsUseCaseProvider)();
});

/// Активная тренировка с упражнениями и подходами, если она есть.
final currentWorkoutWithDetailsProvider =
    StreamProvider.autoDispose<WorkoutEntity?>((ref) {
  final watchWorkout = ref.watch(watchActiveWorkoutWithDetailsUseCaseProvider);
  return watchWorkout();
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
