import 'workout_exception.dart';
import 'get_active_workout_use_case.dart';

class HasActiveWorkoutUseCase {
  final GetActiveWorkoutUseCase _getActiveWorkoutUseCase;

  HasActiveWorkoutUseCase({
    required GetActiveWorkoutUseCase getActiveWorkoutUseCase,
  }) : _getActiveWorkoutUseCase = getActiveWorkoutUseCase;

  Future<bool> call(int userId) async {
    try {
      final activeWorkout = await _getActiveWorkoutUseCase(userId);
      return activeWorkout != null;
    } catch (e) {
      throw WorkoutException('Ошибка при проверке активной тренировки: $e');
    }
  }
}
