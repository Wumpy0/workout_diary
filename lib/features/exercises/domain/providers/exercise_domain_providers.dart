import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/exercise_data_providers.dart';
import '../usecases/exercise_use_cases.dart';

final watchAllExercisesUseCaseProvider =
    Provider<WatchAllExercisesUseCase>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return WatchAllExercisesUseCase(exerciseRepository: exerciseRepo);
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
