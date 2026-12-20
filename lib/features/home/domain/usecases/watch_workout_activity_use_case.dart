import '../../../workout/domain/repositories/workout_repository.dart';
import '../entities/workout_activity_entity.dart';
import 'home_exception.dart';

class WatchWorkoutActivityUseCase {
  final WorkoutRepository _workoutRepository;

  WatchWorkoutActivityUseCase({required WorkoutRepository workoutRepository})
      : _workoutRepository = workoutRepository;

  Stream<WorkoutActivityEntity> call() {
    return _workoutRepository.watchCompletedWorkouts().map((workouts) {
      final dates = workouts.map((workout) => workout.createdAt);
      return WorkoutActivityEntity.fromDates(dates, DateTime.now());
    }).handleError((Object error, StackTrace stack) {
      Error.throwWithStackTrace(
          HomeException('Ошибка загрузки активности: $error'), stack);
    });
  }
}
