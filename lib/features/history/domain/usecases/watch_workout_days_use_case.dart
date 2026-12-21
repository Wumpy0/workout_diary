import '../repositories/history_repository.dart';
import 'history_exception.dart';

class WatchWorkoutDaysUseCase {
  final HistoryRepository _repository;
  WatchWorkoutDaysUseCase({required HistoryRepository repository})
      : _repository = repository;

  Stream<Set<DateTime>> call(DateTime date) async* {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day + 7);
    try {
      await for (final result in _repository.watchDays(start, end)) {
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
