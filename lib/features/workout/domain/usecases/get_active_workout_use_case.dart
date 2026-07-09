import '../entities/workout_entity.dart';
import 'workout_exception.dart';
import '../repositories/workout_repository.dart';

class GetActiveWorkoutUseCase {
  final WorkoutRepository _workoutRepository;

  GetActiveWorkoutUseCase({required WorkoutRepository workoutRepository})
      : _workoutRepository = workoutRepository;

  Future<WorkoutEntity?> call(int userId) async {
    try {
      if (userId <= 0) {
        throw WorkoutException('ID пользователя должен быть положительным');
      }

      final workouts = await _workoutRepository.getWorkoutsByUserId(userId);
      return workouts
          .cast<WorkoutEntity?>()
          .firstWhere(
            (w) => w != null && w.completedAt == null,
            orElse: () => null,
          );
    } catch (e) {
      throw WorkoutException('Ошибка при получении активной тренировки: $e');
    }
  }
}
