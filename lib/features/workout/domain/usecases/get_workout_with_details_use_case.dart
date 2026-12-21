import '../entities/workout_entity.dart';
import '../repositories/workout_repository.dart';
import 'workout_exception.dart';

class GetWorkoutWithDetailsUseCase {
  final WorkoutRepository _workoutRepository;

  GetWorkoutWithDetailsUseCase({required WorkoutRepository workoutRepository})
      : _workoutRepository = workoutRepository;

  Future<WorkoutEntity?> call(int workoutId) async {
    if (workoutId <= 0) {
      throw WorkoutException('ID тренировки должен быть положительным');
    }
    try {
      return await _workoutRepository.getWorkoutWithDetails(workoutId);
    } on WorkoutException {
      rethrow;
    } catch (error, stack) {
      Error.throwWithStackTrace(
        WorkoutException('Ошибка при загрузке деталей тренировки: $error'),
        stack,
      );
    }
  }
}
