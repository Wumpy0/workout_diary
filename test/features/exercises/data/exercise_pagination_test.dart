import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/core/database/app_database.dart';
import 'package:workout_app/features/exercises/data/repositories/exercise_repository_impl.dart';
import 'package:workout_app/features/exercises/domain/entities/exercise_search_criteria.dart';
import 'package:workout_app/features/exercises/domain/usecases/watch_exercises_by_criteria_use_case.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Две полные страницы без повторов и лишней страницы в конце', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final expected = <int>[];
    for (var index = 0; index < 40; index++) {
      expected.add(await db.createExercise(
        name: 'Тестстраница ${index.toString().padLeft(2, '0')} тяга',
        muscleGroup: 'Спина',
        type: 'Базовое',
      ));
    }
    const criteria = ExerciseSearchCriteria(query: 'тестстраница тяга');
    final watch = WatchExercisesByCriteriaUseCase(
      exerciseRepository: ExerciseRepositoryImpl(database: db),
    );
    final ids = <int>[];
    for (var page = 0; page < 2; page++) {
      final result = await watch(criteria, page: page).first;
      expect(result.items, hasLength(20));
      expect(result.hasMore, page == 0);
      ids.addAll(result.items.map((row) => row.exerciseId));
    }
    expect(ids, expected);
  });

  test(
      'Поиск и фильтры применяются до разбиения, одинаковые имена упорядочены по ID',
      () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    Future<int> add(String name, {String type = 'Базовое'}) {
      return db.createExercise(name: name, muscleGroup: 'Спина', type: type);
    }

    final last = await add('Тяга тестовая');
    await add('Тест лишний тяга', type: 'Другое');
    await add('Тест без второго слова');
    final first = await add('Тестовая тяга');
    final second = await add('ТЕСТОВАЯ ТЯГА');
    Future<int> read(int offset) async {
      final rows = await db
          .watchExercisesByCriteria(
            query: 'тест тяг',
            muscleGroup: 'Спина',
            type: 'Базовое',
            limit: 1,
            offset: offset,
          )
          .first;
      return rows.single.exerciseId;
    }

    expect(
        [await read(0), await read(1), await read(2)], [first, second, last]);
  });
}
