import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/exercise_data_providers.dart';
import '../usecases/create_exercise_use_case.dart';
import '../usecases/delete_exercise_use_case.dart';
import '../usecases/exercise_exists_use_case.dart';
import '../usecases/get_all_exercises_use_case.dart';
import '../usecases/get_exercise_by_id_use_case.dart';
import '../usecases/get_exercises_by_muscle_group_use_case.dart';
import '../usecases/watch_all_exercises_use_case.dart';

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
