import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/core/database/app_database.dart';

void main() {
  test('journal works without a profile and only one profile can be stored', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    expect(await db.getCurrentUser(), isNull);
    final workout = await db.createWorkout();
    expect((await db.getCurrentWorkout())?.workoutId, workout);

    await db.createUser(name: 'First');
    await expectLater(db.createUser(name: 'Second'), throwsException);
    await expectLater(
      db.customStatement("INSERT INTO users (singleton, name) VALUES (2, 'Second')"),
      throwsException,
    );
    expect((await db.getCurrentUser())?.name, 'First');

    await db.updateUser(name: 'Updated');
    expect((await db.getCurrentUser())?.name, 'Updated');
    expect((await db.getCurrentWorkout())?.workoutId, workout);
  });

  test('version 1 upgrade retains the newest profile and linked workout data',
      () async {
    final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      raw.execute("""
        CREATE TABLE users (
          user_id INTEGER PRIMARY KEY, name TEXT, birth_date INTEGER,
          gender TEXT, height REAL, created_at INTEGER, updated_at INTEGER
        );
        CREATE TABLE workouts (
          workout_id INTEGER PRIMARY KEY, user_id INTEGER REFERENCES users,
          duration INTEGER, notes TEXT, volume REAL, intensity_avg REAL,
          fatigue_avg REAL, created_at INTEGER, completed_at INTEGER
        );
        CREATE TABLE workout_exercises (
          workout_exercise_id INTEGER PRIMARY KEY,
          workout_id INTEGER REFERENCES workouts ON DELETE CASCADE,
          exercise_id INTEGER, "order" INTEGER
        );
        CREATE TABLE sets (
          set_id INTEGER PRIMARY KEY,
          workout_exercise_id INTEGER REFERENCES workout_exercises,
          "order" INTEGER
        );
        INSERT INTO users VALUES (1, 'Old', NULL, NULL, NULL, 10, 10);
        INSERT INTO users VALUES (2, 'Latest', NULL, NULL, NULL, 20, 20);
        INSERT INTO workouts VALUES (42, 1, 15, 'Notes', 20, 10, 5, 30, 40);
        INSERT INTO workout_exercises VALUES (7, 42, 1, 1);
        INSERT INTO sets VALUES (8, 7, 1);
        PRAGMA user_version = 1;
      """);
    }));
    addTearDown(db.close);

    expect((await db.getCurrentUser())?.name, 'Latest');
    expect((await db.getWorkoutById(42))?.notes, 'Notes');
    final linkedSet = await db.customSelect("""
      SELECT sets.set_id FROM sets
      JOIN workout_exercises USING (workout_exercise_id)
      JOIN workouts USING (workout_id)
      WHERE workouts.workout_id = 42
    """).getSingle();
    expect(linkedSet.read<int>('set_id'), 8);
  });
}
