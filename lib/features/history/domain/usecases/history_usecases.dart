import '../../../workout/domain/entities/workout_entity.dart';
import '../../../workout/domain/repositories/workout_repository.dart';

class HistoryUseCases {
  final WorkoutRepository _workoutRepository;

  HistoryUseCases({required WorkoutRepository workoutRepository})
      : _workoutRepository = workoutRepository;

  Future<List<WorkoutEntity>> getCompleteWorkouts({
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      return await _workoutRepository.getCompletedWorkoutsByDateRange(
        userId: userId,
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      throw HistoryException('Ошибка при загрузке завершённых тренировок: $e');
    }
  }

  Future<List<WorkoutEntity>> getWorkoutsByDateRange({
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      return await _workoutRepository.getWorkoutsByDateRange(
        userId: userId,
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      throw HistoryException('Ошибка при загрузке тренировок по диапозону дат: $e');
    }
  }
}

class HistoryException implements Exception {
  final String message;

  HistoryException(this.message);

  @override
  String toString() => message;
}