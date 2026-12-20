import '../repositories/exercise_repository.dart';
import 'exercise_exception.dart';

class WatchExerciseMuscleGroupsUseCase {
  final ExerciseRepository _exerciseRepository;

  WatchExerciseMuscleGroupsUseCase({
    required ExerciseRepository exerciseRepository,
  }) : _exerciseRepository = exerciseRepository;

  Stream<List<String>> call() async* {
    try {
      await for (final values
          in _exerciseRepository.watchExerciseMuscleGroups()) {
        yield values;
      }
    } on ExerciseException {
      rethrow;
    } catch (error, stack) {
      Error.throwWithStackTrace(
        ExerciseException('Ошибка загрузки групп мышц'),
        stack,
      );
    }
  }
}
