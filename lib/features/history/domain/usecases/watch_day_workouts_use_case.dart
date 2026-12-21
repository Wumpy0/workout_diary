import '../../../workout/domain/entities/workout_entity.dart';
import '../repositories/history_repository.dart';
import 'history_exception.dart';

class WatchDayWorkoutsUseCase {
  final HistoryRepository _repository;
  WatchDayWorkoutsUseCase({required HistoryRepository repository})
      : _repository = repository;

  Stream<List<WorkoutEntity>> call(DateTime date) async* {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day + 1);
    try {
      await for (final result in _repository.watchSessions(start, end)) {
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
