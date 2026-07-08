import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../usecases/workout_usecases.dart';
import '../../data/providers/workout_data_providers.dart';

/// Provider для Use Cases тренировок (Domain слой)
/// Зависит от репозиториев из Data слоя
final workoutUseCasesProvider = Provider<WorkoutUseCases>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  final workoutExerciseRepo = ref.watch(workoutExerciseRepositoryProvider);
  final setRepo = ref.watch(setRepositoryProvider);
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return WorkoutUseCases(
    workoutRepository: workoutRepo,
    workoutExerciseRepository: workoutExerciseRepo,
    setRepository: setRepo,
    exerciseRepository: exerciseRepo,
  );
});
