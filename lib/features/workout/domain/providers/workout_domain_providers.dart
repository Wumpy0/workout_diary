import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../sets/data/providers/set_data_providers.dart';
import '../../data/providers/workout_data_providers.dart';
import '../usecases/workout_use_cases.dart';

final getWorkoutByIdUseCaseProvider = Provider<GetWorkoutByIdUseCase>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return GetWorkoutByIdUseCase(workoutRepository: workoutRepo);
});

final getWorkoutWithDetailsUseCaseProvider =
    Provider<GetWorkoutWithDetailsUseCase>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  final workoutExerciseRepo = ref.watch(workoutExerciseRepositoryProvider);
  final setRepo = ref.watch(setRepositoryProvider);
  return GetWorkoutWithDetailsUseCase(
    workoutRepository: workoutRepo,
    workoutExerciseRepository: workoutExerciseRepo,
    setRepository: setRepo,
  );
});

final completeWorkoutUseCaseProvider = Provider<CompleteWorkoutUseCase>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  final workoutExerciseRepo = ref.watch(workoutExerciseRepositoryProvider);
  return CompleteWorkoutUseCase(
    workoutRepository: workoutRepo,
    workoutExerciseRepository: workoutExerciseRepo,
  );
});

final getActiveWorkoutUseCaseProvider =
    Provider<GetActiveWorkoutUseCase>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return GetActiveWorkoutUseCase(workoutRepository: workoutRepo);
});

final hasActiveWorkoutUseCaseProvider =
    Provider<HasActiveWorkoutUseCase>((ref) {
  final getActiveWorkoutUseCase = ref.watch(getActiveWorkoutUseCaseProvider);
  return HasActiveWorkoutUseCase(
    getActiveWorkoutUseCase: getActiveWorkoutUseCase,
  );
});

final watchUserWorkoutsUseCaseProvider =
    Provider<WatchUserWorkoutsUseCase>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return WatchUserWorkoutsUseCase(workoutRepository: workoutRepo);
});

final addExerciseWithFirstSetUseCaseProvider =
    Provider<AddExerciseWithFirstSetUseCase>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return AddExerciseWithFirstSetUseCase(workoutRepository: workoutRepo);
});
