import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/exercise_data_providers.dart';
import '../usecases/exercise_use_cases.dart';

final getAllExercisesUseCaseProvider = Provider<GetAllExercisesUseCase>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return GetAllExercisesUseCase(exerciseRepository: exerciseRepo);
});

final watchAllExercisesUseCaseProvider =
    Provider<WatchAllExercisesUseCase>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return WatchAllExercisesUseCase(exerciseRepository: exerciseRepo);
});

final getExercisesByMuscleGroupUseCaseProvider =
    Provider<GetExercisesByMuscleGroupUseCase>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return GetExercisesByMuscleGroupUseCase(exerciseRepository: exerciseRepo);
});

final getExerciseByIdUseCaseProvider = Provider<GetExerciseByIdUseCase>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return GetExerciseByIdUseCase(exerciseRepository: exerciseRepo);
});

final createExerciseUseCaseProvider = Provider<CreateExerciseUseCase>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return CreateExerciseUseCase(exerciseRepository: exerciseRepo);
});

final deleteExerciseUseCaseProvider = Provider<DeleteExerciseUseCase>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return DeleteExerciseUseCase(exerciseRepository: exerciseRepo);
});

final exerciseExistsUseCaseProvider = Provider<ExerciseExistsUseCase>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return ExerciseExistsUseCase(exerciseRepository: exerciseRepo);
});
