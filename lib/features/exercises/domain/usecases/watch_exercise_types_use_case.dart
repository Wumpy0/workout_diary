import '../repositories/exercise_repository.dart';
import 'exercise_exception.dart';

class WatchExerciseTypesUseCase {
  final ExerciseRepository _exerciseRepository;

  WatchExerciseTypesUseCase({
    required ExerciseRepository exerciseRepository,
  }) : _exerciseRepository = exerciseRepository;

  Stream<List<String>> call() async* {
    try {
      await for (final values in _exerciseRepository.watchExerciseTypes()) {
        yield values;
      }
    } on ExerciseException {
      rethrow;
    } catch (error, stack) {
      Error.throwWithStackTrace(
        ExerciseException('Ошибка загрузки типов упражнений'),
        stack,
      );
    }
  }
}
