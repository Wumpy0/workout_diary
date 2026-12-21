import '../../../workout/domain/entities/workout_entity.dart';
import '../../../workout/domain/repositories/workout_repository.dart';
import 'history_exception.dart';

class WatchDayWorkoutsUseCase {
  final WorkoutRepository _repository;
  WatchDayWorkoutsUseCase({required WorkoutRepository repository})
      : _repository = repository;

  Stream<List<WorkoutEntity>> call(DateTime date) async* {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day + 1);
    try {
      await for (final result
          in _repository.watchCompletedWorkoutsWithDetails(start, end)) {
        yield result;
      }
    } on HistoryException {
      rethrow;
    } catch (error, stack) {
      Error.throwWithStackTrace(
          HistoryException('Не удалось загрузить историю'), stack);
    }
  }
}
