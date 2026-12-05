import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/exercise_search_criteria.dart';
import '../../domain/entities/exercise_entity.dart';
import '../../domain/providers/exercise_domain_providers.dart';

/// Stream всех упражнений (реактивно обновляется при изменении БД)
/// Presentation слой: для UI
final exercisesStreamProvider = StreamProvider<List<ExerciseEntity>>((ref) {
  final watchAllExercisesUseCase = ref.watch(watchAllExercisesUseCaseProvider);
  return watchAllExercisesUseCase();
});

final exerciseSearchProvider = StreamProvider.autoDispose
    .family<List<ExerciseEntity>, ExerciseSearchCriteria>((ref, criteria) {
  final watchExercises = ref.watch(watchExercisesByCriteriaUseCaseProvider);
  return watchExercises(criteria);
});

/// Future загрузка упражнения по ID (с кэшированием)
/// Presentation слой: для UI
final getExerciseByIdProvider = FutureProvider.autoDispose
    .family<ExerciseEntity?, int>((ref, exerciseId) async {
  final getExerciseByIdUseCase = ref.watch(getExerciseByIdUseCaseProvider);
  return getExerciseByIdUseCase(exerciseId);
});

