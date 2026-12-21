import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../sets/domain/entities/set_entity.dart';
import '../../../workout/domain/entities/workout_entity.dart';
import '../../../workout/domain/repositories/workout_repository.dart';
import '../../domain/entities/workout_details.dart';
import '../../domain/repositories/history_repository.dart';
import '../../domain/usecases/history_exception.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  final AppDatabase _db;
  final WorkoutRepository _workoutRepository;

  HistoryRepositoryImpl({
    required AppDatabase database,
    required WorkoutRepository workoutRepository,
  })  : _db = database,
        _workoutRepository = workoutRepository;

  Expression<bool> _range(DateTime start, DateTime end) {
    final date = _db.workouts.createdAt;
    return date.isBiggerOrEqualValue(start) & date.isSmallerThanValue(end);
  }

  @override
  Stream<Set<DateTime>> watchDays(DateTime start, DateTime end) {
    final w = _db.workouts;
    final query = _db.selectOnly(w)
      ..addColumns([w.createdAt])
      ..where(w.completedAt.isNotNull() & _range(start, end));
    return query.watch().map((rows) => rows.map((row) {
          final d = row.read(w.createdAt)!.toLocal();
          return DateTime(d.year, d.month, d.day);
        }).toSet());
  }

  @override
  Future<void> save(WorkoutEntity original, WorkoutEntity edited) {
    return _db.transaction(() async {
      final id = original.workoutId;
      if (id == null || id != edited.workoutId) {
        throw HistoryException('Неверный ID тренировки');
      }
      final current = await _workoutRepository.getWorkoutWithDetails(id);
      if (current == null ||
          current.completedAt == null ||
          !current.matches(original)) {
        throw HistoryException('Тренировка изменилась. Откройте её заново.');
      }
      final remaining = {
        for (final entry in current.entries) entry.workoutExerciseId!: entry
      };
      for (final item in edited.entries) {
        final old = remaining.remove(item.workoutExerciseId);
        if (item.workoutExerciseId != null &&
            (old == null || old.exerciseId != item.exerciseId)) {
          throw HistoryException('Упражнение не принадлежит тренировке');
        }
        final entryId = item.workoutExerciseId ??
            await _db.addExerciseToWorkout(
                workoutId: id, exerciseId: item.exerciseId);
        await _saveSets(entryId, old?.loadedSets ?? const [], item.loadedSets);
      }
      for (final item in remaining.values.toList().reversed) {
        for (final set in item.loadedSets.reversed) {
          await _db.deleteSet(set.setId!);
        }
        await _db.removeExerciseFromWorkout(item.workoutExerciseId!);
      }
      if (edited.entries.isEmpty) await _db.deleteWorkout(id);
    });
  }

  Future<void> _saveSets(
      int entryId, List<SetEntity> previous, List<SetEntity> edited) async {
    final remaining = {for (final set in previous) set.setId!: set};
    for (final set in edited) {
      final id = set.setId;
      if (id == null) {
        await _db.addSet(
            workoutExerciseId: entryId,
            weight: set.weight,
            reps: set.reps,
            restTime: set.restTime,
            notes: set.notes);
        continue;
      }
      final old = remaining.remove(id);
      if (old == null) {
        throw HistoryException('Подход не принадлежит упражнению');
      }
      if (!set.matches(old)) {
        await _db.updateSetDetails(
          setId: id,
          weight: set.weight,
          reps: set.reps,
          restTime: set.restTime,
          notes: set.notes,
        );
      }
    }
    for (final id in remaining.keys.toList().reversed) {
      await _db.deleteSet(id);
    }
  }
}
