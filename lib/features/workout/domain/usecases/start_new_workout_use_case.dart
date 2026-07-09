import '../entities/workout_entity.dart';
import 'workout_exception.dart';
import '../repositories/workout_repository.dart';
import 'get_active_workout_use_case.dart';

class StartNewWorkoutUseCase {
  final WorkoutRepository _workoutRepository;
  final GetActiveWorkoutUseCase _getActiveWorkoutUseCase;

  StartNewWorkoutUseCase({
    required WorkoutRepository workoutRepository,
    required GetActiveWorkoutUseCase getActiveWorkoutUseCase,
  })  : _workoutRepository = workoutRepository,
        _getActiveWorkoutUseCase = getActiveWorkoutUseCase;

  Future<int> call(int userId) async {
    try {
      if (userId <= 0) {
        throw WorkoutException('ID пользователя должен быть положительным');
      }

      final activeWorkout = await _getActiveWorkoutUseCase(userId);
      if (activeWorkout != null) {
        throw WorkoutException('У вас уже есть активная тренировка');
      }

      return await _workoutRepository.createWorkout(userId: userId);
    } catch (e) {
      throw WorkoutException('Ошибка при начале тренировки: $e');
    }
  }
}
