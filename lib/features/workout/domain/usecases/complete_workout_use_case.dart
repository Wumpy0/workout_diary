import 'workout_exception.dart';
import '../repositories/workout_repository.dart';
import '../repositories/workout_exercise_repository.dart';

class CompleteWorkoutUseCase {
  final WorkoutRepository _workoutRepository;
  final WorkoutExerciseRepository _workoutExerciseRepository;

  CompleteWorkoutUseCase({
    required WorkoutRepository workoutRepository,
    required WorkoutExerciseRepository workoutExerciseRepository,
  })  : _workoutRepository = workoutRepository,
        _workoutExerciseRepository = workoutExerciseRepository;

  Future<void> call(int workoutId) async {
    try {
      if (workoutId <= 0) {
        throw WorkoutException('ID тренировки должен быть положительным');
      }

      final workout = await _workoutRepository.getWorkoutById(workoutId);
      if (workout == null) {
        throw WorkoutException('Тренировка не найдена');
      }

      final exercises =
          await _workoutExerciseRepository.getExercisesInWorkout(workoutId);
      if (exercises.isEmpty) {
        throw WorkoutException(
          'Тренировка должна содержать минимум одно упражнение',
        );
      }

      final updated = await _workoutRepository.updateWorkout(
        workout.copyWith(completedAt: DateTime.now()),
      );
      if (!updated) {
        throw WorkoutException('Не удалось сохранить тренировку');
      }
    } on WorkoutException {
      rethrow;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        WorkoutException('Ошибка при завершении тренировки: $error'),
        stackTrace,
      );
    }
  }
}
