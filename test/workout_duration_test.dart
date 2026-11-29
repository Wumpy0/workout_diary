import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/core/database/app_database.dart';

void main() {
  test('completing a workout saves its duration in whole minutes', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final createdAt = DateTime.utc(2026, 11, 29);
    final workoutId = await db.createWorkout(createdAt: createdAt);
    final workout = (await db.getWorkoutById(workoutId))!;
    final completedAt = workout.createdAt.add(const Duration(seconds: 255));
    await db.updateWorkout(workout.copyWith(completedAt: Value(completedAt)));

    final completed = (await db.getWorkoutById(workoutId))!;
    expect(completed.duration, 4);
    expect(completed.completedAt, completedAt);
    expect(await db.getCurrentWorkout(), isNull);
  });
}
