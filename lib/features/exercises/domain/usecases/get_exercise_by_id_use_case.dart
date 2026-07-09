import '../entities/exercise_entity.dart';
import '../exceptions/exercise_exception.dart';
import '../repositories/exercise_repository.dart';

class GetExerciseByIdUseCase {
  final ExerciseRepository _exerciseRepository;

  GetExerciseByIdUseCase({required ExerciseRepository exerciseRepository})
      : _exerciseRepository = exerciseRepository;

  Future<ExerciseEntity?> call(int exerciseId) async {
    try {
      if (exerciseId <= 0) {
        throw ExerciseException('ID упражнения должен быть положительным');
      }

      return await _exerciseRepository.getExerciseById(exerciseId);
    } catch (e) {
      throw ExerciseException('Ошибка при получении упражнения: $e');
    }
  }
}
