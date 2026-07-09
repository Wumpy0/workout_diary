import '../entities/workout_entity.dart';
import '../repositories/workout_repository.dart';

class WatchUserWorkoutsUseCase {
  final WorkoutRepository _workoutRepository;

  WatchUserWorkoutsUseCase({required WorkoutRepository workoutRepository})
      : _workoutRepository = workoutRepository;

  Stream<List<WorkoutEntity>> call(int userId) {
    return _workoutRepository.watchWorkoutsByUserId(userId).map((workouts) {
      workouts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return workouts;
    });
  }
}
