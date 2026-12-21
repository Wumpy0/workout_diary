import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../../sets/domain/entities/set_entity.dart';
import '../../../workout/domain/entities/workout_entity.dart';
import '../../../workout/domain/entities/workout_exercise_entity.dart';
import '../../domain/entities/workout_details.dart';
import '../../domain/repositories/history_repository.dart';
import '../../domain/usecases/history_exception.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  final AppDatabase _db;
  HistoryRepositoryImpl({required AppDatabase database}) : _db = database;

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

  JoinedSelectStatement<HasResultSet, dynamic> _query(Expression<bool> filter) {
    final w = _db.workouts;
    final we = _db.workoutExercises;
    final e = _db.exercises;
    final s = _db.sets;
    return _db.select(w).join([
      leftOuterJoin(we, we.workoutId.equalsExp(w.workoutId)),
      leftOuterJoin(e, e.exerciseId.equalsExp(we.exerciseId)),
      leftOuterJoin(s, s.workoutExerciseId.equalsExp(we.workoutExerciseId)),
    ])
      ..where(w.completedAt.isNotNull() & filter)
      ..orderBy([
        OrderingTerm.asc(w.createdAt),
        OrderingTerm.asc(w.workoutId),
        OrderingTerm.asc(we.order),
        OrderingTerm.asc(we.workoutExerciseId),
        OrderingTerm.asc(s.order),
        OrderingTerm.asc(s.setId)
      ]);
  }

  List<WorkoutEntity> _mapRows(List<TypedResult> rows) {
    final sessions = <int, WorkoutData>{};
    final items = <int, Map<int, (WorkoutExerciseData, ExerciseEntity)>>{};
    final sets = <int, List<SetEntity>>{};
    for (final row in rows) {
      final workout = row.readTable(_db.workouts);
      final id = workout.workoutId;
      sessions[id] = workout;
      final item = row.readTableOrNull(_db.workoutExercises);
      if (item == null) continue;
      final entry = item.workoutExerciseId;
      final exercise = row.readTable(_db.exercises);
      (items[id] ??= {})[entry] ??= (
        item,
        ExerciseEntity(
            exerciseId: exercise.exerciseId,
            name: exercise.name,
            muscleGroup: exercise.muscleGroup,
            type: exercise.type,
            createdAt: exercise.createdAt,
            description: exercise.description)
      );
      final set = row.readTableOrNull(_db.sets);
      if (set != null) {
        (sets[entry] ??= []).add(SetEntity(
            setId: set.setId,
            workoutExerciseId: entry,
            volume: set.volume,
            weight: set.weight,
            reps: set.reps,
            restTime: set.restTime,
            notes: set.notes));
      }
    }
    return [
      for (final w in sessions.values)
        WorkoutEntity(
            workoutId: w.workoutId,
            createdAt: w.createdAt,
            completedAt: w.completedAt,
            notes: w.notes,
            volume: w.volume,
            workoutExercises: [
              for (final (item, exercise) in (items[w.workoutId] ?? {}).values)
                WorkoutExerciseEntity(
                    workoutExerciseId: item.workoutExerciseId,
                    workoutId: w.workoutId,
                    exerciseId: item.exerciseId,
                    exercise: exercise,
                    notes: item.notes,
                    volume: item.volume,
                    sets: sets[item.workoutExerciseId] ?? const []),
            ])
    ];
  }

  @override
  Stream<List<WorkoutEntity>> watchSessions(DateTime start, DateTime end) {
    return _query(_range(start, end)).watch().map(_mapRows);
  }

  @override
  Future<void> save(WorkoutEntity original, WorkoutEntity edited) {
    return _db.transaction(() async {
      final id = original.workoutId;
      if (id == null || id != edited.workoutId) {
        throw HistoryException('Неверный ID тренировки');
      }
      final current =
          _mapRows(await _query(_db.workouts.workoutId.equals(id)).get())
              .singleOrNull;
      if (current == null || !current.matches(original)) {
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
                workoutId: id, exerciseId: item.exerciseId, notes: item.notes);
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
