import '../entities/workout_entity.dart';
import '../repositories/workout_repository.dart';
import 'workout_exception.dart';

class WatchActiveWorkoutWithDetailsUseCase {
  final WorkoutRepository _workoutRepository;

  WatchActiveWorkoutWithDetailsUseCase(
      {required WorkoutRepository workoutRepository})
      : _workoutRepository = workoutRepository;

  Stream<WorkoutEntity?> call() {
    return _workoutRepository
        .watchCurrentWorkoutWithDetails()
        .handleError((Object error, StackTrace stack) {
      Error.throwWithStackTrace(
        WorkoutException('Ошибка при загрузке активной тренировки: $error'),
        stack,
      );
    });
  }
}
