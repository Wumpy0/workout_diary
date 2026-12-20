import '../../../workout/domain/repositories/workout_repository.dart';
import '../entities/strength_point_entity.dart';
import '../services/strength_index_calculator.dart';
import 'home_exception.dart';

class WatchStrengthIndexUseCase {
  final WorkoutRepository _workoutRepository;
  final StrengthIndexCalculator _calculator;

  WatchStrengthIndexUseCase({
    required WorkoutRepository workoutRepository,
    required StrengthIndexCalculator calculator,
  })  : _workoutRepository = workoutRepository,
        _calculator = calculator;

  Stream<List<StrengthPointEntity>> call() {
    return _workoutRepository
        .watchWorkoutStrengthInputs()
        .map(_calculator.calculate)
        .handleError((Object error, StackTrace stack) {
      Error.throwWithStackTrace(
          HomeException('Ошибка расчёта индекса силы: $error'), stack);
    });
  }
}
