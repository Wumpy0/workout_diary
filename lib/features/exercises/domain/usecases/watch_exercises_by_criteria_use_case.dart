import '../entities/exercise_entity.dart';
import '../entities/exercise_search_criteria.dart';
import '../repositories/exercise_repository.dart';

typedef ExercisePage = ({List<ExerciseEntity> items, bool hasMore});

class WatchExercisesByCriteriaUseCase {
  static const _pageSize = 20;
  final ExerciseRepository _exerciseRepository;

  WatchExercisesByCriteriaUseCase(
      {required ExerciseRepository exerciseRepository})
      : _exerciseRepository = exerciseRepository;

  Stream<ExercisePage> call(ExerciseSearchCriteria criteria,
      {required int page}) {
    if (page < 0) throw RangeError.value(page, 'page');
    // Дополнительная запись позволяет обойтись без COUNT и запроса пустой страницы.
    return _exerciseRepository
        .watchExercisesByCriteria(
      criteria,
      limit: _pageSize + 1,
      offset: page * _pageSize,
    )
        .map((rows) {
      return (
        items: rows.take(_pageSize).toList(),
        hasMore: rows.length > _pageSize
      );
    });
  }
}
