import '../exceptions/exercise_exception.dart';
import '../repositories/exercise_repository.dart';

class DeleteExerciseUseCase {
  final ExerciseRepository _exerciseRepository;

  DeleteExerciseUseCase({required ExerciseRepository exerciseRepository})
      : _exerciseRepository = exerciseRepository;

  Future<void> call(int exerciseId) async {
    try {
      if (exerciseId <= 0) {
        throw ExerciseException('ID упражнения должен быть положительным');
      }

      await _exerciseRepository.deleteExercise(exerciseId);
    } catch (e) {
      throw ExerciseException('Ошибка при удалении упражнения: $e');
    }
  }
}
