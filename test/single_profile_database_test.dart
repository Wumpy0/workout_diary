import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/core/database/app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('SQLite owns the stored search name across connections', () async {
    final directory = await Directory.systemTemp.createTemp('exercise_search_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/workout.db');
    final first = AppDatabase.file(file);
    late int id;
    try {
      id = await first.createExercise(
        name: '  ПОДЪЁМ  ', muscleGroup: 'Спина', type: 'Другое',
      );
      expect((await first.getExerciseById(id))!.normalizedName, 'подъем');
    } finally {
      await first.close();
    }
    final reopened = AppDatabase.file(file);
    addTearDown(reopened.close);
    await reopened.customStatement(
      'UPDATE exercises SET name = ? WHERE exercise_id = ?', [' Мой жим ', id],
    );
    final matches = await reopened.watchExercisesByCriteria(query: 'мой жим').first;
    expect(matches.single.exerciseId, id);
    expect(matches.single.normalizedName, 'мой жим');
    await expectLater(
      reopened.customStatement(
        'UPDATE exercises SET normalized_name = ? WHERE exercise_id = ?', ['x', id],
      ),
      throwsA(predicate((e) => e.toString().contains('generated column'))),
    );
  });

  test('searches Russian names literally and prioritizes prefixes', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final rows = await db.watchExercisesByCriteria(query: ' жИм ').first;
    expect(rows.first.name.toLowerCase(), startsWith('жим'));
    expect(rows.last.name.toLowerCase(), isNot(startsWith('жим')));
    final filtered = await db.watchExercisesByCriteria(
      query: 'ЖИМ', muscleGroup: 'Квадрицепс', type: 'Базовое',
    ).first;
    expect(filtered.map((row) => row.name), ['Жим ногами']);
    final lying = await db.watchExercisesByCriteria(query: 'лежа').first;
    expect(lying.map((row) => row.name), contains('Жим штанги лёжа'));
    for (final literal in ['%', '_']) {
      expect(await db.watchExercisesByCriteria(query: literal).first, isEmpty);
    }
  });

  test('creates the exercise catalog from the bundled asset', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);

    final catalog = await db.select(db.exercises).get();
    expect(catalog, hasLength(112));
    final pullUp = catalog.singleWhere(
      (exercise) => exercise.name == 'Подтягивания прямым хватом',
    );
    expect(pullUp.muscleGroup, 'Спина');
    expect(pullUp.type, 'Базовое');
  });

  test('journal works without a profile and only one profile can be stored', () async {
    final db = AppDatabase.inMemory();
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
}
