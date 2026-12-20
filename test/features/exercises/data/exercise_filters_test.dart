import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/core/database/app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Фильтры обновляются без дубликатов и сортируются независимо', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    await db.delete(db.exercises).go();
    final groups = StreamIterator(db.watchExerciseMuscleGroups());
    final types = StreamIterator(db.watchExerciseTypes());
    addTearDown(groups.cancel);
    addTearDown(types.cancel);

    Future<void> check(
        List<String> expectedGroups, List<String> expectedTypes) async {
      expect(await groups.moveNext(), isTrue);
      expect(groups.current, expectedGroups);
      expect(await types.moveNext(), isTrue);
      expect(types.current, expectedTypes);
    }

    await check([], []);
    await db.createExercise(
        name: 'Тяга', muscleGroup: 'Спина', type: 'Базовое');
    await check(['Спина'], ['Базовое']);
    await db.transaction(() async {
      await db.createExercise(
          name: 'Жим', muscleGroup: 'Грудь', type: 'Базовое');
      await db.createExercise(
          name: 'Сведение', muscleGroup: 'Грудь', type: 'Изолирующее');
    });
    await check(['Грудь', 'Спина'], ['Базовое', 'Изолирующее']);
  });
}
