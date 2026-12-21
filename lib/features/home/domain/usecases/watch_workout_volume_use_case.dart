import '../../../workout/domain/entities/workout_metric_point.dart';
import '../../../workout/domain/repositories/workout_repository.dart';
import 'home_exception.dart';

class WatchWorkoutVolumeUseCase {
  final WorkoutRepository _workoutRepository;

  WatchWorkoutVolumeUseCase({required WorkoutRepository workoutRepository})
      : _workoutRepository = workoutRepository;

  Stream<List<WorkoutMetricPoint>> call({required int limit}) {
    return _workoutRepository
        .watchRecentWorkoutVolume(limit: limit)
        .handleError(
      (Object error, StackTrace stack) {
        Error.throwWithStackTrace(
          HomeException('Ошибка загрузки объёма: $error'),
          stack,
        );
      },
    );
  }
}
