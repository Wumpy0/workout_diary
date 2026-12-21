import '../../../workout/domain/entities/workout_entity.dart';

abstract class HistoryRepository {
  Stream<Set<DateTime>> watchDays(DateTime start, DateTime end);
  Stream<List<WorkoutEntity>> watchSessions(DateTime start, DateTime end);
  Future<void> save(WorkoutEntity original, WorkoutEntity edited);
}
