import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/core/database/app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late List<ExerciseData> catalog;

  setUp(() async {
    db = AppDatabase.inMemory();
    catalog = await (db.select(db.exercises)..limit(3)).get();
  });
  tearDown(() => db.close());

  Future<int> add(int workout, int index) async {
    final item = await db.addExerciseToWorkout(
      workoutId: workout,
      exerciseId: catalog[index].exerciseId,
    );
    return db.addSet(workoutExerciseId: item, weight: 20, reps: 5);
  }

  test(
      'Без истории видны первые 10 упражнений, с историей — только недавние без повторов',
      () async {
    final recent = db.watchRecentExercises(fallbackLimit: 10);
    final first = await recent.first;
    final sorted =
        await db.watchExercisesByCriteria(query: '', limit: 10).first;
    expect(first, sorted);
    final old = await db.createWorkout(completedAt: DateTime(2026, 1, 1));
    await add(old, 0);
    await add(old, 1);
    final newer = await db.createWorkout(completedAt: DateTime(2026, 1, 2));
    await add(newer, 1);
    await add(await db.createWorkout(), 2);
    expect(await recent.first, [catalog[1], catalog[0]]);
  });

  test(
      'Удаление пустого упражнения сохраняет другие упражнения и завершённые тренировки',
      () async {
    final history = await db.createWorkout(completedAt: DateTime(2026));
    final saved = await add(history, 0);
    final active = await db.createWorkout();
    final first = await add(active, 1);
    final second = await add(active, 2);
    expect(await db.deleteActiveSet(saved), 0);
    expect(await db.deleteActiveSet(first), 1);
    expect(await db.deleteActiveSet(first), 0);
    expect((await db.getExercisesInWorkout(active)).single.order, 1);
    expect((await db.getWorkoutById(active))!.volume, 100);
    expect(await db.deleteActiveSet(second), 1);
    expect(await db.getWorkoutById(active), isNull);
    expect((await db.select(db.sets).getSingle()).setId, saved);
    expect(await db.getWorkoutById(history), isNotNull);
  });
}
