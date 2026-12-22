import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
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
        name: '  ПОДЪЁМ  ',
        muscleGroup: 'Спина',
        type: 'Другое',
      );
      expect((await first.getExerciseById(id))!.normalizedName, 'подъем');
    } finally {
      await first.close();
    }
    final reopened = AppDatabase.file(file);
    addTearDown(reopened.close);
    await reopened.customStatement(
      'UPDATE exercises SET name = ? WHERE exercise_id = ?',
      [' Мой жим ', id],
    );
    final matches = await reopened
        .watchExercisesByCriteria(limit: 50, query: 'мой жим')
        .first;
    expect(matches.single.exerciseId, id);
    expect(matches.single.normalizedName, 'мой жим');
    await expectLater(
      reopened.customStatement(
        'UPDATE exercises SET normalized_name = ? WHERE exercise_id = ?',
        ['x', id],
      ),
      throwsA(predicate((e) => e.toString().contains('generated column'))),
    );
  });

  test('searches Russian names literally and prioritizes prefixes', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    await db.delete(db.exercises).go();
    for (final name in [
      'Жим штанги лёжа',
      'Жим ногами',
      'Французский жим лёжа'
    ]) {
      await db.createExercise(
        name: name,
        muscleGroup: name == 'Жим ногами' ? 'Квадрицепс' : 'Грудь',
        type: 'Базовое',
      );
    }
    final rows =
        await db.watchExercisesByCriteria(limit: 50, query: ' жИм ').first;
    expect(rows.first.name.toLowerCase(), startsWith('жим'));
    expect(rows.last.name.toLowerCase(), isNot(startsWith('жим')));
    final filtered = await db
        .watchExercisesByCriteria(
          limit: 50,
          query: 'ЖИМ',
          muscleGroup: 'Квадрицепс',
          type: 'Базовое',
        )
        .first;
    expect(filtered.map((row) => row.name), ['Жим ногами']);
    final lying =
        await db.watchExercisesByCriteria(limit: 50, query: 'лежа').first;
    expect(lying.map((row) => row.name), contains('Жим штанги лёжа'));
    for (final literal in ['%', '_']) {
      expect(await db.watchExercisesByCriteria(limit: 50, query: literal).first,
          isEmpty);
    }
  });

  test('Поиск требует все фрагменты независимо от порядка, регистра и пробелов',
      () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    await db.delete(db.exercises).go();
    for (final name in [
      'Жим штанги лёжа',
      'Лёжа жим гантелей',
      'Жим стоя',
      'Разведение лёжа'
    ]) {
      await db.createExercise(
          name: name, muscleGroup: 'Грудь', type: 'Базовое');
    }

    Future<List<String>> search(String query) async {
      final rows =
          await db.watchExercisesByCriteria(query: query, limit: 20).first;
      return rows.map((row) => row.name).toList();
    }

    final matches = await search('жим лёжа');
    expect(matches, ['Жим штанги лёжа', 'Лёжа жим гантелей']);
    expect(await search('  ЖИМ  \tжим ЛЕЖА '), matches);
    expect(await search('лёжа жим'), matches.reversed.toList());
    expect(await search('жим шт леж'), ['Жим штанги лёжа']);
    expect(await search('жим приседания'), isEmpty);
    expect(await search('   '), await search(''));
  });

  test('creates the exercise catalog from the bundled asset', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);

    final catalog = await db.select(db.exercises).get();
    final source = await rootBundle.loadString('assets/exercises.json');
    final entries = (jsonDecode(source) as List).cast<Map<String, dynamic>>();
    expect(catalog, isNotEmpty);
    expect(catalog.map((row) => row.normalizedName).toSet(),
        hasLength(entries.length));
    expect(
      catalog
          .map((row) => (row.name, row.muscleGroup, row.type, row.description)),
      unorderedEquals(entries.map((entry) => (
            entry['name'],
            entry['muscleGroup'],
            entry['type'],
            entry['description'] ?? ''
          ))),
    );
  });

  test('journal works without a profile and only one profile can be stored',
      () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);

    expect(await db.getCurrentUser(), isNull);
    final workout = await db.createWorkout();
    expect((await db.getCurrentWorkout())?.workoutId, workout);

    await db.createUser(name: 'First');
    await expectLater(db.createUser(name: 'Second'), throwsException);
    await expectLater(
      db.customStatement(
          "INSERT INTO users (singleton, name) VALUES (2, 'Second')"),
      throwsException,
    );
    expect((await db.getCurrentUser())?.name, 'First');

    await db.updateUser(name: 'Updated');
    expect((await db.getCurrentUser())?.name, 'Updated');
    expect((await db.getCurrentWorkout())?.workoutId, workout);
  });
}
