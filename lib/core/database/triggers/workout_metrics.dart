part of '../app_database.dart';

// CROSS JOIN задаёт обход по дате от новых тренировок к старым до LIMIT 5.
// До начала текущей тренировки. Дубли одного упражнения занимают одну позицию.
const _previousMax = '''
  SELECT MAX(result) FROM (
    SELECT MAX(e.best_estimated_1rm) AS result
    FROM workouts w
    CROSS JOIN workout_exercises e ON e.workout_id = w.workout_id
    WHERE e.exercise_id = workout_exercises.exercise_id
      AND w.completed_at IS NOT NULL AND e.best_estimated_1rm IS NOT NULL
      AND (w.created_at, w.workout_id) < (
        SELECT created_at, workout_id FROM workouts
        WHERE workout_id = workout_exercises.workout_id
      )
    GROUP BY w.created_at, w.workout_id
    ORDER BY w.created_at DESC, w.workout_id DESC LIMIT 5
  )
''';

extension _WorkoutMetrics on AppDatabase {
  Future<void> _createMetricTriggers() async {
    await customStatement('''
      CREATE TRIGGER delete_workout_entries BEFORE DELETE ON workouts
      BEGIN
        DELETE FROM workout_exercises WHERE workout_id = OLD.workout_id;
      END
    ''');
    await customStatement('''
      CREATE TRIGGER delete_entry_sets BEFORE DELETE ON workout_exercises
      BEGIN
        DELETE FROM sets WHERE workout_exercise_id = OLD.workout_exercise_id;
      END
    ''');
    await customStatement('''
      CREATE TRIGGER assign_reference AFTER INSERT ON workout_exercises
      BEGIN
        UPDATE workout_exercises SET reference_1rm = ($_previousMax)
        WHERE workout_exercise_id = NEW.workout_exercise_id;
      END
    ''');

    for (final (name, event, row) in [
      ('insert', 'INSERT ON sets', 'NEW'),
      (
        'update',
        'UPDATE OF weight, reps ON sets WHEN OLD.weight IS NOT NEW.weight OR OLD.reps IS NOT NEW.reps',
        'NEW'
      ),
      ('delete', 'DELETE ON sets', 'OLD'),
    ]) {
      final setIntensity = row == 'OLD'
          ? ''
          : '''
        UPDATE sets SET intensity = COALESCE((
          SELECT NEW.weight / reference_1rm * 100.0 FROM workout_exercises
          WHERE workout_exercise_id = NEW.workout_exercise_id AND NEW.weight > 0
        ), 0)
        WHERE set_id = NEW.set_id ${name == 'update' ? 'AND OLD.weight IS NOT NEW.weight' : ''};
      ''';
      await customStatement('''
        CREATE TRIGGER set_metrics_$name AFTER $event
        BEGIN
          $setIntensity
          UPDATE workout_exercises
          SET (volume, best_estimated_1rm, intensity_avg) = (
            SELECT COALESCE(SUM(volume), 0),
              MAX(CASE WHEN reps BETWEEN 1 AND 10 AND weight > 0
                THEN estimated_1rm END),
              COALESCE(AVG(NULLIF(intensity, 0)), 0)
            FROM sets WHERE workout_exercise_id = $row.workout_exercise_id
          )
          WHERE workout_exercise_id = $row.workout_exercise_id;
        END
      ''');
    }

    await customStatement('''
      CREATE TRIGGER apply_reference AFTER UPDATE OF reference_1rm ON workout_exercises
      WHEN OLD.reference_1rm IS NOT NEW.reference_1rm
      BEGIN
        UPDATE sets SET intensity = CASE WHEN weight > 0
          THEN COALESCE(weight / NEW.reference_1rm * 100.0, 0) ELSE 0 END
        WHERE workout_exercise_id = NEW.workout_exercise_id;
        UPDATE workout_exercises SET intensity_avg = (
          SELECT COALESCE(AVG(NULLIF(intensity, 0)), 0) FROM sets
          WHERE workout_exercise_id = NEW.workout_exercise_id
        ) WHERE workout_exercise_id = NEW.workout_exercise_id;
      END
    ''');

    // Объединяем подходы повторных записей перед усреднением по упражнениям.
    for (final (name, event, row) in [
      ('update', 'UPDATE OF volume, intensity_avg', 'NEW'),
      ('delete', 'DELETE', 'OLD'),
    ]) {
      await customStatement('''
        CREATE TRIGGER workout_metrics_$name AFTER $event ON workout_exercises
        BEGIN
          UPDATE workouts SET
            volume = (SELECT COALESCE(SUM(volume), 0) FROM workout_exercises
                      WHERE workout_id = $row.workout_id),
            intensity_avg = (SELECT COALESCE(AVG(score), 0) FROM (
              SELECT AVG(s.intensity) AS score
              FROM workout_exercises e JOIN sets s USING (workout_exercise_id)
              WHERE e.workout_id = $row.workout_id AND s.intensity > 0
              GROUP BY e.exercise_id
            ))
          WHERE workout_id = $row.workout_id;
        END
      ''');
    }
  }

  // Очередь принадлежит соединению. При пакетном редактировании собираем
  // изменения одного упражнения в одной тренировке до окончания транзакции.
  Future<void> _prepareMetricUpdates() async {
    await customStatement('PRAGMA recursive_triggers = ON');
    await customStatement('CREATE TEMP TABLE metric_batch (active INTEGER)');
    await customStatement('''
      CREATE TEMP TABLE changed_results (
        exercise_id INTEGER, started INTEGER, workout_id INTEGER,
        PRIMARY KEY(exercise_id, started, workout_id)
      )
    ''');
    await customStatement('''
      CREATE TEMP TRIGGER flush_result AFTER INSERT ON changed_results
      WHEN NOT EXISTS (SELECT 1 FROM metric_batch)
      BEGIN
        DELETE FROM changed_results WHERE rowid = NEW.rowid;
      END
    ''');
    // Окно включает также тренировки без оценки. После пятого пригодного
    // результата старая тренировка больше не влияет на опорный максимум.
    await customStatement('''
      CREATE TEMP TRIGGER recalculate_references AFTER DELETE ON changed_results
      BEGIN
        UPDATE workout_exercises SET reference_1rm = ($_previousMax)
        WHERE exercise_id = OLD.exercise_id AND workout_id IN (
          SELECT workout_id FROM (
            SELECT w.workout_id,
              COUNT(MAX(CASE WHEN w.completed_at IS NOT NULL THEN e.best_estimated_1rm END))
              OVER (ORDER BY w.created_at, w.workout_id
                    ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS previous
            FROM workout_exercises e JOIN workouts w USING (workout_id)
            WHERE e.exercise_id = OLD.exercise_id
              AND (w.created_at, w.workout_id) > (OLD.started, OLD.workout_id)
            GROUP BY w.created_at, w.workout_id
          ) WHERE previous < 5
        );
      END
    ''');
    for (final (name, event, condition) in [
      (
        'change',
        'UPDATE OF best_estimated_1rm',
        'OLD.best_estimated_1rm IS NOT NEW.best_estimated_1rm'
      ),
      ('remove', 'DELETE', 'OLD.best_estimated_1rm IS NOT NULL'),
    ]) {
      await customStatement('''
        CREATE TEMP TRIGGER result_$name AFTER $event ON workout_exercises
        WHEN $condition
        BEGIN
          INSERT OR IGNORE INTO changed_results
          SELECT OLD.exercise_id, created_at, workout_id FROM workouts
          WHERE workout_id = OLD.workout_id AND completed_at IS NOT NULL;
        END
      ''');
    }
    await customStatement('''
      CREATE TEMP TRIGGER workout_dates AFTER UPDATE OF created_at, completed_at ON workouts
      WHEN OLD.created_at IS NOT NEW.created_at OR
           (OLD.completed_at IS NULL) != (NEW.completed_at IS NULL)
      BEGIN
        UPDATE workout_exercises SET reference_1rm = ($_previousMax)
        WHERE workout_id = NEW.workout_id AND OLD.created_at IS NOT NEW.created_at;
        INSERT OR IGNORE INTO changed_results
        SELECT DISTINCT exercise_id, OLD.created_at, OLD.workout_id FROM workout_exercises
        WHERE workout_id = OLD.workout_id AND OLD.completed_at IS NOT NULL
          AND best_estimated_1rm IS NOT NULL;
        INSERT OR IGNORE INTO changed_results
        SELECT DISTINCT exercise_id, NEW.created_at, NEW.workout_id FROM workout_exercises
        WHERE workout_id = NEW.workout_id AND NEW.completed_at IS NOT NULL
          AND best_estimated_1rm IS NOT NULL;
      END
    ''');
  }
}
