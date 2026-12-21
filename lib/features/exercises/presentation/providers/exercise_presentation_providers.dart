import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/exercise_search_criteria.dart';
import '../../domain/entities/exercise_entity.dart';
import '../../domain/providers/exercise_domain_providers.dart';
import '../../domain/usecases/watch_exercises_by_criteria_use_case.dart';

final exerciseMuscleGroupsProvider =
    StreamProvider.autoDispose<List<String>>((ref) {
  final watchOptions = ref.watch(watchExerciseMuscleGroupsUseCaseProvider);
  return watchOptions();
});

final exerciseTypesProvider = StreamProvider.autoDispose<List<String>>((ref) {
  final watchOptions = ref.watch(watchExerciseTypesUseCaseProvider);
  return watchOptions();
});

final exerciseSearchProvider = StreamProvider.autoDispose
    .family<ExercisePage, ({ExerciseSearchCriteria criteria, int page})>(
        (ref, request) {
  final watchExercises = ref.watch(watchExercisesByCriteriaUseCaseProvider);
  return watchExercises(request.criteria, page: request.page);
});

final recentExercisesProvider =
    StreamProvider.autoDispose<List<ExerciseEntity>>((ref) {
  final watchRecent = ref.watch(watchRecentExercisesUseCaseProvider);
  return watchRecent();
});
