import '../entities/workout_entity.dart';
import 'workout_exception.dart';
import '../repositories/workout_repository.dart';

class GetWorkoutByIdUseCase {
  final WorkoutRepository _workoutRepository;

  GetWorkoutByIdUseCase({required WorkoutRepository workoutRepository})
      : _workoutRepository = workoutRepository;

  Future<WorkoutEntity?> call(int workoutId) async {
    try {
      if (workoutId <= 0) {
        throw WorkoutException('ID тренировки должен быть положительным');
      }

      return await _workoutRepository.getWorkoutById(workoutId);
    } catch (e) {
      throw WorkoutException('Ошибка при загрузке тренировки: $e');
    }
  }
}
