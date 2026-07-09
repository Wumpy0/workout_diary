import '../exceptions/exercise_exception.dart';
import '../repositories/exercise_repository.dart';

class ExerciseExistsUseCase {
  final ExerciseRepository _exerciseRepository;

  ExerciseExistsUseCase({required ExerciseRepository exerciseRepository})
      : _exerciseRepository = exerciseRepository;

  Future<bool> call(String name) async {
    try {
      final exercises = await _exerciseRepository.getAllExercises();
      return exercises.any((e) => e.name.toLowerCase() == name.toLowerCase());
    } catch (e) {
      throw ExerciseException('Ошибка при проверке упражнения: $e');
    }
  }
}
