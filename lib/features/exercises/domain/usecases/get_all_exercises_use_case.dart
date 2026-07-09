import '../entities/exercise_entity.dart';
import '../exceptions/exercise_exception.dart';
import '../repositories/exercise_repository.dart';

class GetAllExercisesUseCase {
  final ExerciseRepository _exerciseRepository;

  GetAllExercisesUseCase({required ExerciseRepository exerciseRepository})
      : _exerciseRepository = exerciseRepository;

  Future<List<ExerciseEntity>> call() async {
    try {
      final exercises = await _exerciseRepository.getAllExercises();
      exercises.sort((a, b) => a.name.compareTo(b.name));
      return exercises;
    } catch (e) {
      throw ExerciseException('Ошибка при загрузке упражнений: $e');
    }
  }
}
