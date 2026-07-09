import 'workout_exception.dart';
import '../repositories/workout_repository.dart';

class DeleteWorkoutUseCase {
  final WorkoutRepository _workoutRepository;

  DeleteWorkoutUseCase({required WorkoutRepository workoutRepository})
      : _workoutRepository = workoutRepository;

  Future<void> call(int workoutId) async {
    try {
      if (workoutId <= 0) {
        throw WorkoutException('ID тренировки должен быть положительным');
      }

      final workout = await _workoutRepository.getWorkoutById(workoutId);
      if (workout != null && workout.completedAt == null) {
        throw WorkoutException(
          'Нельзя удалить активную тренировку. Завершите её сначала.',
        );
      }

      await _workoutRepository.deleteWorkout(workoutId);
    } catch (e) {
      throw WorkoutException('Ошибка при удалении тренировки: $e');
    }
  }
}
