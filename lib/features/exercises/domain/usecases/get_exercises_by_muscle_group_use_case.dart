import '../entities/exercise_entity.dart';
import '../exceptions/exercise_exception.dart';
import '../repositories/exercise_repository.dart';

class GetExercisesByMuscleGroupUseCase {
  final ExerciseRepository _exerciseRepository;

  GetExercisesByMuscleGroupUseCase(
      {required ExerciseRepository exerciseRepository})
      : _exerciseRepository = exerciseRepository;

  Future<List<ExerciseEntity>> call(String muscleGroup) async {
    try {
      if (muscleGroup.isEmpty) {
        throw ExerciseException('Мышечная группа не может быть пустой');
      }

      final exercises =
          await _exerciseRepository.getExercisesByMuscleGroup(muscleGroup);
      exercises.sort((a, b) => a.name.compareTo(b.name));
      return exercises;
    } catch (e) {
      throw ExerciseException(
        'Ошибка при загрузке упражнений по группе: $e',
      );
    }
  }
}
