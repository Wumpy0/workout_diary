part of 'app_database.dart';

extension WorkoutTransactions on AppDatabase {
  /// Пересчитываем историю один раз на упражнение после всех правок.
  Future<T> editWorkout<T>(Future<T> Function() edit) {
    return transaction(() async {
      await customStatement('INSERT INTO metric_batch VALUES (1)');
      final result = await edit();
      await customStatement('DELETE FROM metric_batch');
      await customStatement('DELETE FROM changed_results');
      return result;
    });
  }

  /// Удаляет подход только из активной тренировки и очищает пустые связи.
  Future<int> deleteActiveSet(int setId) {
    return transaction(() async {
      final query = select(sets).join([
        innerJoin(
          workoutExercises,
          workoutExercises.workoutExerciseId.equalsExp(sets.workoutExerciseId),
        ),
        innerJoin(
          workouts,
          workouts.workoutId.equalsExp(workoutExercises.workoutId),
        ),
      ])
        ..where(sets.setId.equals(setId) & workouts.completedAt.isNull());
      final row = await query.getSingleOrNull();
      if (row == null) return 0;
      final item = row.readTable(workoutExercises);
      final count = await deleteSet(setId);
      if ((await getSetsForExercise(item.workoutExerciseId)).isEmpty) {
        await removeExerciseFromWorkout(item.workoutExerciseId);
        if ((await getExercisesInWorkout(item.workoutId)).isEmpty) {
          await deleteWorkout(item.workoutId);
        }
      }
      return count;
    });
  }

  /// Создать тренировку с упражнениями и подходами в одной транзакции
  ///
  /// Если произойдет ошибка на любом этапе, все изменения откатятся.
  ///
  /// Параметры:
  /// - [exercises]: список упражнений с подходами
  ///   Формат: [{'exerciseId': int, 'sets': [{'weight': double, 'reps': int}]}]
  /// - [createdAt], [completedAt] — необязательны
  ///
  /// Возвращает: ID созданной тренировки
  Future<int> createWorkoutWithExercisesTransaction({
    required List<Map<String, dynamic>> exercises,
    DateTime? createdAt,
    DateTime? completedAt,
  }) async {
    return editWorkout(() async {
      // Шаг 1: Создаём тренировку (volume будет рассчитана триггерами)
      final workoutId = await createWorkout(
        createdAt: createdAt,
        completedAt: completedAt,
      );

      // Шаг 2: Добавляем упражнения и подходы
      for (final exercise in exercises) {
        final exerciseId = exercise['exerciseId'] as int;
        final sets = exercise['sets'] as List<Map<String, dynamic>>?;

        // Добавляем упражнение к тренировке
        final weId = await addExerciseToWorkout(
          workoutId: workoutId,
          exerciseId: exerciseId,
        );

        // Добавляем все подходы для этого упражнения
        if (sets != null && sets.isNotEmpty) {
          for (final set in sets) {
            await addSet(
              workoutExerciseId: weId,
              weight: set['weight'] as double,
              reps: set['reps'] as int,
              restTime: set['restTime'] as int?,
              notes: set['notes'] as String?,
            );
          }
        }
      }

      return workoutId;
    });
  }

  /// Добавить несколько подходов за раз (batch операция)
  ///
  /// Использует транзакцию для обеспечения консистентности
  Future<List<int>> addSetsBatch({
    required int workoutExerciseId,
    required List<Map<String, dynamic>> sets,
  }) async {
    return editWorkout(() async {
      final ids = <int>[];
      for (final set in sets) {
        final id = await addSet(
          workoutExerciseId: workoutExerciseId,
          weight: set['weight'] as double,
          reps: set['reps'] as int,
          restTime: set['restTime'] as int?,
          notes: set['notes'] as String?,
        );
        ids.add(id);
      }
      return ids;
    });
  }

  /// Каскадное удаление выполняют триггеры в той же транзакции.
  Future<void> deleteWorkoutCascadeTransaction(int workoutId) {
    return editWorkout(() async {
      await deleteWorkout(workoutId);
    });
  }
}
