import '../entities/workout_entity.dart';
import 'workout_exception.dart';
import '../repositories/workout_repository.dart';

class GetUserWorkoutsUseCase {
  final WorkoutRepository _workoutRepository;

  GetUserWorkoutsUseCase({required WorkoutRepository workoutRepository})
      : _workoutRepository = workoutRepository;

  Future<List<WorkoutEntity>> call(int userId) async {
    try {
      if (userId <= 0) {
        throw WorkoutException('ID пользователя должен быть положительным');
      }

      final workouts = await _workoutRepository.getWorkoutsByUserId(userId);
      workouts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return workouts;
    } catch (e) {
      throw WorkoutException('Ошибка при загрузке тренировок: $e');
    }
  }
}
