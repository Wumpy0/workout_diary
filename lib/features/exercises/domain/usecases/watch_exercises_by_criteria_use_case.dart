import '../entities/exercise_entity.dart';
import '../entities/exercise_search_criteria.dart';
import '../repositories/exercise_repository.dart';

class WatchExercisesByCriteriaUseCase {
  final ExerciseRepository _exerciseRepository;

  WatchExercisesByCriteriaUseCase({required ExerciseRepository exerciseRepository})
      : _exerciseRepository = exerciseRepository;

  Stream<List<ExerciseEntity>> call(ExerciseSearchCriteria criteria) {
    return _exerciseRepository.watchExercisesByCriteria(criteria);
  }
}
