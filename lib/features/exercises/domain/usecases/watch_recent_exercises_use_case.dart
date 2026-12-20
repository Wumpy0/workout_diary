import '../repositories/exercise_repository.dart';
import '../entities/exercise_entity.dart';
import 'exercise_exception.dart';

class WatchRecentExercisesUseCase {
  final ExerciseRepository _exerciseRepository;

  WatchRecentExercisesUseCase({required ExerciseRepository exerciseRepository})
      : _exerciseRepository = exerciseRepository;

  Stream<List<ExerciseEntity>> call() async* {
    try {
      await for (final items
          in _exerciseRepository.watchRecentExercises(fallbackLimit: 10)) {
        yield items;
      }
    } on ExerciseException {
      rethrow;
    } catch (error, stack) {
      Error.throwWithStackTrace(
          ExerciseException('Не удалось загрузить упражнения'), stack);
    }
  }
}
