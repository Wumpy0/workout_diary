import 'package:flutter_riverpod/flutter_riverpod.dart';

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

final startNewWorkoutUseCaseProvider = Provider<StartNewWorkoutUseCase>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  final getActiveWorkoutUseCase = ref.watch(getActiveWorkoutUseCaseProvider);
  return StartNewWorkoutUseCase(
    workoutRepository: workoutRepo,
    getActiveWorkoutUseCase: getActiveWorkoutUseCase,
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

final getActiveWorkoutUseCaseProvider = Provider<GetActiveWorkoutUseCase>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return GetActiveWorkoutUseCase(workoutRepository: workoutRepo);
});

final hasActiveWorkoutUseCaseProvider = Provider<HasActiveWorkoutUseCase>((ref) {
  final getActiveWorkoutUseCase = ref.watch(getActiveWorkoutUseCaseProvider);
  return HasActiveWorkoutUseCase(
    getActiveWorkoutUseCase: getActiveWorkoutUseCase,
  );
});

final getUserWorkoutsUseCaseProvider = Provider<GetUserWorkoutsUseCase>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return GetUserWorkoutsUseCase(workoutRepository: workoutRepo);
});

final watchUserWorkoutsUseCaseProvider =
    Provider<WatchUserWorkoutsUseCase>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return WatchUserWorkoutsUseCase(workoutRepository: workoutRepo);
});

final deleteWorkoutUseCaseProvider = Provider<DeleteWorkoutUseCase>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return DeleteWorkoutUseCase(workoutRepository: workoutRepo);
});

final addNoteToWorkoutUseCaseProvider = Provider<AddNoteToWorkoutUseCase>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return AddNoteToWorkoutUseCase(workoutRepository: workoutRepo);
});
