import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/exercise_data_providers.dart';
import '../usecases/exercise_use_cases.dart';

final watchExerciseMuscleGroupsUseCaseProvider =
    Provider<WatchExerciseMuscleGroupsUseCase>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return WatchExerciseMuscleGroupsUseCase(exerciseRepository: exerciseRepo);
});

final watchExerciseTypesUseCaseProvider =
    Provider<WatchExerciseTypesUseCase>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return WatchExerciseTypesUseCase(exerciseRepository: exerciseRepo);
});

final getExerciseByIdUseCaseProvider = Provider<GetExerciseByIdUseCase>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return GetExerciseByIdUseCase(exerciseRepository: exerciseRepo);
});

final createExerciseUseCaseProvider = Provider<CreateExerciseUseCase>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return CreateExerciseUseCase(exerciseRepository: exerciseRepo);
});

final watchExercisesByCriteriaUseCaseProvider =
    Provider<WatchExercisesByCriteriaUseCase>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return WatchExercisesByCriteriaUseCase(exerciseRepository: exerciseRepo);
});

final watchRecentExercisesUseCaseProvider =
    Provider<WatchRecentExercisesUseCase>((ref) {
  final repository = ref.watch(exerciseRepositoryProvider);
  return WatchRecentExercisesUseCase(exerciseRepository: repository);
});
