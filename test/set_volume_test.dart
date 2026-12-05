import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/core/database/app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('SQLite computes set volume and propagates it to workout totals', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final workoutId = await db.createWorkout();
    final exercise = await (db.select(db.exercises)..limit(1)).getSingle();
    final entryId = await db.addExerciseToWorkout(
      workoutId: workoutId,
      exerciseId: exercise.exerciseId,
    );
    final id = await db.addSet(workoutExerciseId: entryId);

    Future<void> expectVolumes(double expected) async {
      expect((await db.select(db.sets).getSingle()).volume, expected);
      expect((await db.select(db.workoutExercises).getSingle()).volume, expected);
      expect((await db.getWorkoutById(workoutId))!.volume, expected);
    }

    await expectVolumes(0);
    final set = await db.select(db.sets).getSingle();
    await db.updateSet(set.copyWith(weight: 50.5, reps: 10));
    await expectVolumes(505);
    await db.customStatement('UPDATE sets SET reps = 8 WHERE set_id = ?', [id]);
    await expectVolumes(404);
    await expectLater(
      db.customStatement('UPDATE sets SET volume = 1 WHERE set_id = ?', [id]),
      throwsA(predicate((e) => e.toString().contains('generated column'))),
    );
  });
}
