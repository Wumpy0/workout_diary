import '../entities/workout_entity.dart';
import 'workout_exception.dart';
import '../repositories/workout_repository.dart';

class GetActiveWorkoutUseCase {
  final WorkoutRepository _workoutRepository;

  GetActiveWorkoutUseCase({required WorkoutRepository workoutRepository})
      : _workoutRepository = workoutRepository;

  Future<WorkoutEntity?> call() async {
    try {
      return await _workoutRepository.getCurrentWorkout();
    } catch (e) {
      throw WorkoutException('Ошибка при получении активной тренировки: $e');
    }
  }
}
