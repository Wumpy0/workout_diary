import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/workout_entity.dart';
import '../../domain/providers/workout_domain_providers.dart';
import '../../../profile/domain/providers/profile_domain_providers.dart';

/// Stream тренировок текущего пользователя (реактивно обновляется)
final userWorkoutsStreamProvider = StreamProvider<List<WorkoutEntity>>((ref) {
  final userIdAsync = ref.watch(userIdProvider);
  
  return userIdAsync.when(
    loading: () => Stream.value([]),
    error: (err, stack) => Stream.value([]),
    data: (userId) {
      if (userId == null) return Stream.value([]);
      final workoutUseCases = ref.watch(workoutUseCasesProvider);
      return workoutUseCases.watchUserWorkouts(userId);
    },
  );
});

/// Текущая активная тренировка (если есть)
final currentWorkoutProvider = FutureProvider<WorkoutEntity?>((ref) async {
  final userId = await ref.watch(userIdProvider.future);
  final workoutUseCases = ref.watch(workoutUseCasesProvider);
  return workoutUseCases.getActiveWorkout(userId);
});

/// Future загрузка конкретной тренировки по ID
final getWorkoutByIdProvider = FutureProvider
    .autoDispose
    .family<WorkoutEntity?, int>((ref, workoutId) async {
  final workoutUseCases = ref.watch(workoutUseCasesProvider);
  // Получаем полные данные через use cases
  return workoutUseCases.getWorkoutById(workoutId);
});

/// Проверка наличия текущей активной тренировки
final hasOngoingWorkoutProvider = FutureProvider<bool>((ref) async {
  final userId = await ref.watch(userIdProvider.future);
  final workoutUseCases = ref.watch(workoutUseCasesProvider);
  return workoutUseCases.hasActiveWorkout(userId);
});
