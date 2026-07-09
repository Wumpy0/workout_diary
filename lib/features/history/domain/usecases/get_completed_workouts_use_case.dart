import '../../../workout/domain/entities/workout_entity.dart';
import '../../../workout/domain/repositories/workout_repository.dart';
import 'history_exception.dart';

class GetCompletedWorkoutsUseCase {
  GetCompletedWorkoutsUseCase(this._workoutRepository);

  final WorkoutRepository _workoutRepository;

  Future<List<WorkoutEntity>> call({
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
}
