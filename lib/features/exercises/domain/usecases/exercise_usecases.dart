import '../../data/models/exercise_model.dart';
import '../../data/repositories/exercise_repository.dart';

class ExerciseUseCases {
  final ExerciseRepository _exerciseRepository;

  ExerciseUseCases({required ExerciseRepository exerciseRepository})
      : _exerciseRepository = exerciseRepository;

  Future<List<ExerciseModel>> getAllExercises() async {
    try {
      final exercises = await _exerciseRepository.getAllExercises();
      exercises.sort((a, b) => a.name.compareTo(b.name));
      return exercises;
    } catch (e) {
      throw ExerciseException('Ошибка при загрузке упражнений: $e');
    }
  }

  Stream<List<ExerciseModel>> watchAllExercisesForUI() {
    return _exerciseRepository.watchAllExercises().map((exercises) {
      exercises.sort((a, b) => a.name.compareTo(b.name));
      return exercises;
    });
  }

  Future<List<ExerciseModel>> getExercisesByMuscleGroup(String muscleGroup) async {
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
          'Ошибка при загрузке упражнений по группе: $e');
    }
  }

  Future<int> createNewExercise({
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

  Future<ExerciseModel?> getExerciseById(int exerciseId) async {
    try {
      if (exerciseId <= 0) {
        throw ExerciseException('ID упражнения должен быть положительным');
      }

      return await _exerciseRepository.getExerciseById(exerciseId);
    } catch (e) {
      throw ExerciseException('Ошибка при получении упражнения: $e');
    }
  }

  Future<void> deleteExercise(int exerciseId) async {
    try {
      if (exerciseId <= 0) {
        throw ExerciseException('ID упражнения должен быть положительным');
      }

      await _exerciseRepository.deleteExercise(exerciseId);
    } catch (e) {
      throw ExerciseException('Ошибка при удалении упражнения: $e');
    }
  }

  Future<bool> exerciseExists(String name) async {
    try {
      final exercises = await _exerciseRepository.getAllExercises();
      return exercises.any((e) => e.name.toLowerCase() == name.toLowerCase());
    } catch (e) {
      throw ExerciseException('Ошибка при проверке упражнения: $e');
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
          'Название упражнения не может быть длиннее 100 символов');
    }
  }
}

class ExerciseException implements Exception {
  final String message;

  ExerciseException(this.message);

  @override
  String toString() => message;
}
