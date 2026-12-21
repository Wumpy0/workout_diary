import '../../../workout/domain/entities/workout_metric_point.dart';
import '../../../workout/domain/repositories/workout_repository.dart';
import 'home_exception.dart';

class WatchWorkoutIntensityUseCase {
  final WorkoutRepository _workoutRepository;

  WatchWorkoutIntensityUseCase({required WorkoutRepository workoutRepository})
      : _workoutRepository = workoutRepository;

  Stream<List<WorkoutMetricPoint>> call({required int limit}) {
    return _workoutRepository
        .watchRecentWorkoutIntensity(limit: limit)
        .handleError(
      (Object error, StackTrace stack) {
        Error.throwWithStackTrace(
          HomeException('Ошибка загрузки интенсивности: $error'),
          stack,
        );
      },
    );
  }
}
