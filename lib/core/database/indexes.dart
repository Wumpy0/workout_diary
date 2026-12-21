part of 'app_database.dart';

extension _DatabaseIndexes on AppDatabase {
  Future<void> _createIndexes() async {
    // SQLite использует exercise_id (rowid) для одинаковых имён.
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_exercises_name ON exercises(normalized_name)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_workouts_createdAt ON workouts(created_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_we_workout_exercise ON workout_exercises(workout_id, exercise_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_we_exerciseId ON workout_exercises(exercise_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_sets_workoutExerciseId ON sets(workout_exercise_id)',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_sets_workoutExercise_order ON sets(workout_exercise_id, "order") WHERE "order" > 0',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_workout_exercises_workout_order ON workout_exercises(workout_id, "order") WHERE "order" > 0',
    );
  }
}
