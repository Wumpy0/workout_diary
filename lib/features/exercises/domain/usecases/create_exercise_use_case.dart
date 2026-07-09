import '../exceptions/exercise_exception.dart';
import '../repositories/exercise_repository.dart';

class CreateExerciseUseCase {
  final ExerciseRepository _exerciseRepository;

  CreateExerciseUseCase({required ExerciseRepository exerciseRepository})
      : _exerciseRepository = exerciseRepository;

  Future<int> call({
    required String name,
    required String muscleGroup,
    required String type,
    String? description,
  }) async {
    try {
      _validateExerciseInput(name, muscleGroup, type);

      final cleanName = name.trim();
      final cleanDescription = description?.trim();

      return await _exerciseRepository.createExercise(
        name: cleanName,
        muscleGroup: muscleGroup,
        type: type,
        description: cleanDescription,
      );
    } catch (e) {
      throw ExerciseException('Ошибка при создании упражнения: $e');
    }
  }

  void _validateExerciseInput(String name, String muscleGroup, String type) {
    if (name.isEmpty) {
      throw ExerciseException('Название упражнения не может быть пустым');
    }

    if (muscleGroup.isEmpty) {
      throw ExerciseException('Мышечная группа не может быть пустой');
    }

    if (type.isEmpty) {
      throw ExerciseException('Тип упражнения не может быть пустым');
    }

    if (name.length > 100) {
      throw ExerciseException(
        'Название упражнения не может быть длиннее 100 символов',
      );
    }
  }
}
