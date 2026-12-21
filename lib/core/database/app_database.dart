import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'tables/user_table.dart';
import 'tables/workout_table.dart';
import 'tables/exercise_table.dart';
import 'tables/workout_exercise_table.dart';
import 'tables/set_table.dart';

/// Основная конфигурация базы данных
/// 
/// Использует Drift для работы с SQLite.
/// Обеспечивает типобезопасность и реактивное программирование.
part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Users,
    Workouts,
    Exercises,
    WorkoutExercises,
    Sets,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.file(File file) : super(_fileConnection(file));

  AppDatabase.inMemory() : super(NativeDatabase.memory(setup: _configureSearch));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _createTriggers();
      await _seedExercises();
    },
  );

  // TRIGGERS AND INDEXES

  /// Создаёт триггеры и индексы для автоматического расчёта объёма упражнений и тренировок
  Future<void> _createTriggers() async {
    // Включаем рекурсивные триггеры для SQLite
    await customStatement('PRAGMA recursive_triggers = ON');
    
    // Создаём индексы для оптимизации запросов
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_workouts_createdAt ON workouts(created_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_we_workoutId ON workout_exercises(workout_id)',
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

    // Триггер 1: При вставке нового подхода обновляем volume в workout_exercises
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS update_workout_exercise_volume_on_set_insert
      AFTER INSERT ON sets
      FOR EACH ROW
      BEGIN
        UPDATE workout_exercises
        SET volume = (
          SELECT COALESCE(SUM(volume), 0)
          FROM sets
          WHERE workout_exercise_id = NEW.workout_exercise_id
        )
        WHERE workout_exercise_id = NEW.workout_exercise_id;
      END
    ''');

    // Триггер 2: При обновлении подхода обновляем volume в workout_exercises
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS update_workout_exercise_volume_on_set_update
      AFTER UPDATE ON sets
      FOR EACH ROW
      BEGIN
        UPDATE workout_exercises
        SET volume = (
          SELECT COALESCE(SUM(volume), 0)
          FROM sets
          WHERE workout_exercise_id = NEW.workout_exercise_id
        )
        WHERE workout_exercise_id = NEW.workout_exercise_id;
      END
    ''');

    // Триггер 3: При удалении подхода обновляем volume в workout_exercises
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS update_workout_exercise_volume_on_set_delete
      AFTER DELETE ON sets
      FOR EACH ROW
      BEGIN
        UPDATE workout_exercises
        SET volume = (
          SELECT COALESCE(SUM(volume), 0)
          FROM sets
          WHERE workout_exercise_id = OLD.workout_exercise_id
        )
        WHERE workout_exercise_id = OLD.workout_exercise_id;
      END
    ''');

    // Триггер 4: При обновлении volume в workout_exercises обновляем volume в workouts
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS update_workout_volume_on_exercise_volume_update
      AFTER UPDATE OF volume ON workout_exercises
      FOR EACH ROW
      BEGIN
        UPDATE workouts
        SET volume = (
          SELECT COALESCE(SUM(volume), 0)
          FROM workout_exercises
          WHERE workout_id = NEW.workout_id
        )
        WHERE workout_id = NEW.workout_id;
      END
    ''');

    // Триггер 5: При вставке нового упражнения в workout_exercises обновляем volume в workouts
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS update_workout_volume_on_exercise_insert
      AFTER INSERT ON workout_exercises
      FOR EACH ROW
      BEGIN
        UPDATE workouts
        SET volume = (
          SELECT COALESCE(SUM(volume), 0)
          FROM workout_exercises
          WHERE workout_id = NEW.workout_id
        )
        WHERE workout_id = NEW.workout_id;
      END
    ''');

    // Триггер 6: При удалении упражнения в workout_exercises обновляем volume в workouts
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS update_workout_volume_on_exercise_delete
      AFTER DELETE ON workout_exercises
      FOR EACH ROW
      BEGIN
        UPDATE workouts
        SET volume = (
          SELECT COALESCE(SUM(volume), 0)
          FROM workout_exercises
          WHERE workout_id = OLD.workout_id
        )
        WHERE workout_id = OLD.workout_id;
      END
    ''');

    // Триггер 7: При завершении тренировки рассчитываем длительность в целых минутах.
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS update_workout_duration_on_time_change
      AFTER UPDATE OF completed_at ON workouts
      FOR EACH ROW
      WHEN NEW.completed_at IS NOT NULL AND OLD.completed_at IS NULL
      BEGIN
        UPDATE workouts
        SET duration = MAX(0, (NEW.completed_at - NEW.created_at) / 60)
        WHERE workout_id = NEW.workout_id AND duration = 0;
      END
    ''');

    // Триггер 8: При вставке нового упражнения в тренировку автоматически назначаем порядок
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS assign_workout_exercise_order_on_insert
      AFTER INSERT ON workout_exercises
      FOR EACH ROW
      WHEN NEW."order" IS NULL OR NEW."order" <= 0
      BEGIN
        UPDATE workout_exercises
        SET "order" = (
          COALESCE((SELECT MAX("order") FROM workout_exercises WHERE workout_id = NEW.workout_id), 0) + 1
        )
        WHERE workout_exercise_id = NEW.workout_exercise_id;
      END
    ''');

    // Триггер 9: При вставке нового подхода автоматически назначаем порядок внутри упражнения
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS assign_set_order_on_insert
      AFTER INSERT ON sets
      FOR EACH ROW
      WHEN NEW."order" IS NULL OR NEW."order" <= 0
      BEGIN
        UPDATE sets
        SET "order" = (
          COALESCE((SELECT MAX("order") FROM sets WHERE workout_exercise_id = NEW.workout_exercise_id), 0) + 1
        )
        WHERE set_id = NEW.set_id;
      END
    ''');

    // Триггер 10: При удалении упражнения/сета пересчитываем порядок плотным образом
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS rebuild_workout_exercise_order_on_delete
      AFTER DELETE ON workout_exercises
      FOR EACH ROW
      BEGIN
        UPDATE workout_exercises
        SET "order" = (
          SELECT rn
          FROM (
            SELECT workout_exercise_id, ROW_NUMBER() OVER (ORDER BY "order", workout_exercise_id) AS rn
            FROM workout_exercises
            WHERE workout_id = OLD.workout_id
          ) AS ranked
          WHERE ranked.workout_exercise_id = workout_exercises.workout_exercise_id
        )
        WHERE workout_id = OLD.workout_id;
      END
    ''');

    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS rebuild_set_order_on_delete
      AFTER DELETE ON sets
      FOR EACH ROW
      BEGIN
        UPDATE sets
        SET "order" = (
          SELECT rn
          FROM (
            SELECT set_id, ROW_NUMBER() OVER (ORDER BY "order", set_id) AS rn
            FROM sets
            WHERE workout_exercise_id = OLD.workout_exercise_id
          ) AS ranked
          WHERE ranked.set_id = sets.set_id
        )
        WHERE workout_exercise_id = OLD.workout_exercise_id;
      END
    ''');

    // Триггер 11: При вставке элемента в середину сдвигаем последующие элементы вправо
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS shift_workout_exercise_order_on_insert
      AFTER INSERT ON workout_exercises
      FOR EACH ROW
      WHEN NEW."order" IS NOT NULL AND NEW."order" > 0
      BEGIN
        UPDATE workout_exercises
        SET "order" = "order" + 1
        WHERE workout_id = NEW.workout_id
          AND workout_exercise_id <> NEW.workout_exercise_id
          AND "order" >= NEW."order";
      END
    ''');

    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS shift_set_order_on_insert
      AFTER INSERT ON sets
      FOR EACH ROW
      WHEN NEW."order" IS NOT NULL AND NEW."order" > 0
      BEGIN
        UPDATE sets
        SET "order" = "order" + 1
        WHERE workout_exercise_id = NEW.workout_exercise_id
          AND set_id <> NEW.set_id
          AND "order" >= NEW."order";
      END
    ''');
  }

  // ──────────────────────────────────────────────────────────────────
  // USER QUERIES
  // ──────────────────────────────────────────────────────────────────

  Future<UserData?> getCurrentUser() => select(users).getSingleOrNull();

  /// Создать нового пользователя
  Future<int> createUser({
    required String name,
    DateTime? birthDate,
    String? gender,
    double? height,
  }) =>
      into(users).insert(
        UsersCompanion(
          name: Value(name),
          birthDate: Value(birthDate),
          gender: Value(gender),
          height: Value(height),
        ),
      );

  /// Обновить пользователя
  /// Обновляет только изменяемые поля. createdAt не меняется.
  Future<bool> updateUser({
    required String name,
    DateTime? birthDate,
    String? gender,
    double? height,
  }) async {
    final rowsAffected = await update(users).write(
      UsersCompanion(
        name: Value(name),
        birthDate: Value(birthDate),
        gender: Value(gender),
        height: Value(height),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return rowsAffected > 0;
  }

  // ──────────────────────────────────────────────────────────────────
  // EXERCISE QUERIES
  // ──────────────────────────────────────────────────────────────────

  /// Получить все упражнения
  Future<List<ExerciseData>> getAllExercises() => select(exercises).get();

  /// Пока нет истории, показываем начало каталога вместо пустого списка.
  Stream<List<ExerciseData>> watchRecentExercises({required int fallbackLimit}) {
    return customSelect(
      '''
      WITH recent AS (
        SELECT we.exercise_id, MAX(w.completed_at) AS last_used
        FROM workout_exercises we
        JOIN workouts w ON w.workout_id = we.workout_id
        WHERE w.completed_at IS NOT NULL
        GROUP BY we.exercise_id
      )
      SELECT e.* FROM exercises e
      LEFT JOIN recent r ON r.exercise_id = e.exercise_id
      WHERE r.exercise_id IS NOT NULL OR NOT EXISTS (SELECT 1 FROM recent)
      ORDER BY r.last_used DESC, e.normalized_name, e.exercise_id
      LIMIT CASE WHEN EXISTS (SELECT 1 FROM recent) THEN -1 ELSE ? END
      ''',
      variables: [Variable.withInt(fallbackLimit)],
      readsFrom: {exercises, workoutExercises, workouts},
    ).map((row) => exercises.map(row.data)).watch();
  }

  /// Получить все группы мышц
  Stream<List<String>> watchExerciseMuscleGroups() {
    final column = exercises.muscleGroup;
    final query = selectOnly(exercises, distinct: true)
      ..addColumns([column])
      ..orderBy([OrderingTerm.asc(column)]);
    return query.map((row) => row.read(column)!).watch();
  }

  /// Получить все типы упражнений
  Stream<List<String>> watchExerciseTypes() {
    final column = exercises.type;
    final query = selectOnly(exercises, distinct: true)
      ..addColumns([column])
      ..orderBy([OrderingTerm.asc(column)]);
    return query.map((row) => row.read(column)!).watch();
  }

  /// Получить упражнения по фильтру
  Stream<List<ExerciseData>> watchExercisesByCriteria({
    required String query,
    String? muscleGroup,
    String? type,
  }) {
    final normalizedName = exercises.normalizedName;
    final term = _normalizeExerciseName(query);
    final position = FunctionCallExpression<int>(
      'instr', [normalizedName, Variable.withString(term)],
    );
    final statement = select(exercises);
    if (term.isNotEmpty) {
      statement.where((_) => position.isBiggerThanValue(0));
    }
    if (muscleGroup != null) {
      statement.where((e) => e.muscleGroup.equals(muscleGroup));
    }
    if (type != null) {
      statement.where((e) => e.type.equals(type));
    }
    statement.orderBy([
      if (term.isNotEmpty) (_) => OrderingTerm.desc(position.equals(1)),
      (_) => OrderingTerm.asc(normalizedName),
      (e) => OrderingTerm.asc(e.exerciseId),
    ]);
    return statement.watch();
  }

  /// Получить упражнение по ID
  Future<ExerciseData?> getExerciseById(int exerciseId) =>
      (select(exercises)..where((e) => e.exerciseId.equals(exerciseId)))
          .getSingleOrNull();

  /// Получить упражнения по мышечной группе
  Future<List<ExerciseData>> getExercisesByMuscleGroup(String muscleGroup) =>
      (select(exercises)..where((e) => e.muscleGroup.equals(muscleGroup)))
          .get();

  /// Создать новое упражнение
  Future<int> createExercise({
    required String name,
    required String muscleGroup,
    required String type,
    String? description,
  }) =>
      into(exercises).insert(
        ExercisesCompanion(
          name: Value(name),
          muscleGroup: Value(muscleGroup),
          type: Value(type),
          description: Value(description ?? ''),
        ),
      );

  /// Удалить упражнение
  Future<int> deleteExercise(int exerciseId) =>
      (delete(exercises)..where((e) => e.exerciseId.equals(exerciseId)))
          .go();

  // ──────────────────────────────────────────────────────────────────
  // WORKOUT QUERIES
  // ──────────────────────────────────────────────────────────────────

  /// Получить все тренировки пользователя
  Future<List<WorkoutData>> getWorkouts() => select(workouts).get();

  /// Получить все тренировки пользователя (Stream)
  Stream<List<WorkoutData>> watchWorkouts() => select(workouts).watch();

  /// Получить тренировку по ID
  Future<WorkoutData?> getWorkoutById(int workoutId) =>
      (select(workouts)..where((w) => w.workoutId.equals(workoutId)))
          .getSingleOrNull();

  /// Получить тренировки за конкретный период
  Future<List<WorkoutData>> getWorkoutsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    print('🔍 DB getWorkoutsByDateRange: from=$startDate to=$endDate');
    final result = await (select(workouts)
          ..where((w) =>
              w.createdAt.isBetweenValues(startDate, endDate)))
        .get();
    print('✅ DB getWorkoutsByDateRange: найдено ${result.length} тренировок');
    for (final w in result) {
      print('   - id=${w.workoutId}, completedAt=${w.completedAt}, createdAt=${w.createdAt}');
    }
    return result;
  }

  /// Последняя незавершённая тренировка.
  Future<WorkoutData?> getCurrentWorkout() =>
      (select(workouts)
        ..where((w) => w.completedAt.isNull())
        ..orderBy([
          (w) => OrderingTerm.desc(w.createdAt),
          (w) => OrderingTerm.desc(w.workoutId),
        ])
        ..limit(1))
      .getSingleOrNull();

  /// Создать новую тренировку.
  /// Необязательные поля: `notes`,
  /// `createdAt`, `completedAt` — передавайте их только если нужно переопределить.
  Future<int> createWorkout({
    String? notes,
    DateTime? createdAt,
    DateTime? completedAt,
  }) =>
      into(workouts).insert(
        WorkoutsCompanion(
          notes: notes != null ? Value(notes) : const Value.absent(),
          createdAt: createdAt != null ? Value(createdAt) : const Value.absent(),
          completedAt: completedAt != null ? Value(completedAt) : const Value.absent(),
        ),
      );

  /// Обновить тренировку.
  /// Обновляет только поля `notes`, `createdAt`, `completedAt`.
  /// Возвращает `true`, если обновление прошло успешно, `false` если тренировка не изменилась.
  Future<bool> updateWorkout(WorkoutData workout) {
    return updateWorkoutDetails(
      workoutId: workout.workoutId,
      notes: workout.notes,
      createdAt: workout.createdAt,
      completedAt: workout.completedAt,
    );
  }

  Future<bool> updateWorkoutDetails({
    required int workoutId,
    required String notes,
    required DateTime createdAt,
    required DateTime? completedAt,
  }) async {
    final rowsAffected = await (update(workouts)
          ..where((w) => w.workoutId.equals(workoutId)))
        .write(
      WorkoutsCompanion(
        notes: Value(notes),
        createdAt: Value(createdAt),
        completedAt: Value(completedAt),
      ),
    );
    return rowsAffected > 0;
  }

  /// Удалить тренировку
  Future<int> deleteWorkout(int workoutId) =>
      (delete(workouts)..where((w) => w.workoutId.equals(workoutId)))
          .go();

  // ──────────────────────────────────────────────────────────────────
  // WORKOUT_EXERCISE QUERIES
  // ──────────────────────────────────────────────────────────────────

  /// Получить все упражнения в тренировке
  Future<List<WorkoutExerciseData>> getExercisesInWorkout(int workoutId) =>
      (select(workoutExercises)
            ..where((we) => we.workoutId.equals(workoutId))
            ..orderBy([
              (we) => OrderingTerm(expression: we.order, mode: OrderingMode.asc),
              (we) => OrderingTerm(expression: we.workoutExerciseId, mode: OrderingMode.asc),
            ]))
          .get();

  /// Получить все упражнения в тренировке (Stream)
  Stream<List<WorkoutExerciseData>> watchExercisesInWorkout(int workoutId) =>
      (select(workoutExercises)
            ..where((we) => we.workoutId.equals(workoutId))
            ..orderBy([
              (we) => OrderingTerm(expression: we.order, mode: OrderingMode.asc),
              (we) => OrderingTerm(expression: we.workoutExerciseId, mode: OrderingMode.asc),
            ]))
          .watch();

  /// Создать связь упражнения с тренировкой
  Future<int> addExerciseToWorkout({
    required int workoutId,
    required int exerciseId,
    String? notes,
  }) =>
      into(workoutExercises).insert(
        WorkoutExercisesCompanion.insert(
          workoutId: workoutId,
          exerciseId: exerciseId,
          notes: notes != null ? Value(notes) : const Value.absent(),
        ),
      );

  /// Удалить упражнение из тренировки
  Future<int> removeExerciseFromWorkout(int workoutExerciseId) =>
      (delete(workoutExercises)
            ..where((we) => we.workoutExerciseId.equals(workoutExerciseId)))
          .go();

  // ──────────────────────────────────────────────────────────────────
  // SET QUERIES
  // ──────────────────────────────────────────────────────────────────

  /// Получить все подходы упражнения
  Future<List<SetData>> getSetsForExercise(int workoutExerciseId) =>
      (select(sets)
            ..where((s) => s.workoutExerciseId.equals(workoutExerciseId))
            ..orderBy([
              (s) => OrderingTerm(expression: s.order, mode: OrderingMode.asc),
              (s) => OrderingTerm(expression: s.setId, mode: OrderingMode.asc),
            ]))
          .get();

  /// Получить все подходы упражнения (Stream)
  Stream<List<SetData>> watchSetsForExercise(int workoutExerciseId) =>
      (select(sets)
            ..where((s) => s.workoutExerciseId.equals(workoutExerciseId))
            ..orderBy([
              (s) => OrderingTerm(expression: s.order, mode: OrderingMode.asc),
              (s) => OrderingTerm(expression: s.setId, mode: OrderingMode.asc),
            ]))
          .watch();

  /// Добавить подход
  Future<int> addSet({
    required int workoutExerciseId,
    double? weight,
    int? reps,
    int? restTime,
    String? notes,
  }) {
    return into(sets).insert(
      SetsCompanion(
        workoutExerciseId: Value(workoutExerciseId),
        weight: weight != null ? Value(weight) : const Value.absent(),
        reps: reps != null ? Value(reps) : const Value.absent(),
        restTime: Value(restTime ?? 60),
        notes: Value(notes ?? ''),
      ),
    );
  }

  /// Обновить подход
  Future<bool> updateSet(SetData set) {
    return updateSetDetails(
      setId: set.setId,
      weight: set.weight,
      reps: set.reps,
      restTime: set.restTime,
      notes: set.notes,
    );
  }

  Future<bool> updateSetDetails({
    required int setId,
    required double weight,
    required int reps,
    required int restTime,
    required String notes,
  }) async {
    final rowsAffected = await (update(sets)..where((s) => s.setId.equals(setId)))
        .write(
      SetsCompanion(
        weight: Value(weight),
        reps: Value(reps),
        restTime: Value(restTime),
        notes: Value(notes),
      ),
    );
    return rowsAffected > 0;
  }

  /// Удаляет подход только из активной тренировки и очищает пустые связи.
  Future<int> deleteActiveSet(int setId) {
    return transaction(() async {
      final query = select(sets).join([
        innerJoin(
          workoutExercises,
          workoutExercises.workoutExerciseId.equalsExp(sets.workoutExerciseId),
        ),
        innerJoin(
          workouts,
          workouts.workoutId.equalsExp(workoutExercises.workoutId),
        ),
      ])..where(sets.setId.equals(setId) & workouts.completedAt.isNull());
      final row = await query.getSingleOrNull();
      if (row == null) return 0;
      final item = row.readTable(workoutExercises);
      final count = await deleteSet(setId);
      if ((await getSetsForExercise(item.workoutExerciseId)).isEmpty) {
        await removeExerciseFromWorkout(item.workoutExerciseId);
        if ((await getExercisesInWorkout(item.workoutId)).isEmpty) {
          await deleteWorkout(item.workoutId);
        }
      }
      return count;
    });
  }

  Future<int> deleteSet(int setId) =>
      (delete(sets)..where((s) => s.setId.equals(setId))).go();

  // ──────────────────────────────────────────────────────────────────
  // COMPLEX QUERIES (JOIN'ы и аналитика)
  // ──────────────────────────────────────────────────────────────────

  /// Сохраняем в потоке и завершённые тренировки без подходов.
  Stream<List<({int workoutId, DateTime createdAt, int? exerciseId, double? weight, int? reps})>>
      watchWorkoutStrengthInputs() {
    final query = selectOnly(workouts)
      ..addColumns([
        workouts.workoutId, workouts.createdAt,
        workoutExercises.exerciseId, sets.weight, sets.reps,
      ])
      ..join([
        leftOuterJoin(workoutExercises,
            workoutExercises.workoutId.equalsExp(workouts.workoutId), useColumns: false),
        leftOuterJoin(sets,
            sets.workoutExerciseId.equalsExp(workoutExercises.workoutExerciseId), useColumns: false),
      ])
      ..where(workouts.completedAt.isNotNull())
      ..orderBy([
        OrderingTerm.asc(workouts.createdAt),
        OrderingTerm.asc(workouts.workoutId),
      ]);

    return query.map((row) => (
      workoutId: row.read(workouts.workoutId)!,
      createdAt: row.read(workouts.createdAt)!,
      exerciseId: row.read(workoutExercises.exerciseId),
      weight: row.read(sets.weight),
      reps: row.read(sets.reps),
    )).watch();
  }

  /// Получить полную информацию о тренировке одним JOIN запросом.
  /// Значительно быстрее, чем множественные отдельные запросы
  Future<Map<String, dynamic>> getCompleteWorkout(int workoutId) async {
    final query = select(workouts).join([
      leftOuterJoin(
        workoutExercises,
        workoutExercises.workoutId.equalsExp(workouts.workoutId),
      ),
      leftOuterJoin(
        exercises,
        exercises.exerciseId.equalsExp(workoutExercises.exerciseId),
      ),
    ])
      ..where(workouts.workoutId.equals(workoutId))
      ..orderBy([
        OrderingTerm(expression: workoutExercises.order, mode: OrderingMode.asc),
        OrderingTerm(expression: workoutExercises.workoutExerciseId, mode: OrderingMode.asc),
      ]);

    final rows = await query.get();
    if (rows.isEmpty) return {};

    // Собираем информацию о тренировке
    final workoutData = rows.first.readTable(workouts);
    
    // Группируем упражнения
    final exercisesMap = <int, Map<String, dynamic>>{};
    for (final row in rows) {
      final we = row.readTableOrNull(workoutExercises);
      final exercise = row.readTableOrNull(exercises);
      
      if (we != null && exercise != null) {
        if (!exercisesMap.containsKey(we.workoutExerciseId)) {
          exercisesMap[we.workoutExerciseId] = {
            'workout_exercise_id': we.workoutExerciseId,
            'exercise': exercise,
            'volume': we.volume,
            'intensity_avg': we.intensityAvg,
            'fatigue_avg': we.fatigueAvg,
            'sets': <SetData>[],
          };
        }
      }
    }

    // Получаем подходы (это уже оптимизировано - один запрос для всех)
    if (exercisesMap.isNotEmpty) {
      for (final weId in exercisesMap.keys) {
        final setsList = await getSetsForExercise(weId);
        exercisesMap[weId]!['sets'] = setsList;
      }
    }

    return {
      'workout': workoutData,
      'exercises': exercisesMap.values.toList(),
    };
  }

  /// Получить пагинированные тренировки пользователя
  Future<List<WorkoutData>> getWorkoutsPaginated({
    int offset = 0,
    int limit = 20,
  }) =>
      (select(workouts)
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)])
            ..limit(limit, offset: offset))
          .get();

  /// Stream пагинированных тренировок пользователя
  Stream<List<WorkoutData>> watchWorkoutsPaginated({
    int offset = 0,
    int limit = 20,
  }) =>
      (select(workouts)
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)])
            ..limit(limit, offset: offset))
          .watch();

  /// Получить статистику за период
  Future<Map<String, dynamic>> getStatisticsForPeriod({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final workouts = await getWorkoutsByDateRange(
      startDate: startDate,
      endDate: endDate,
    );

    int totalDuration = 0;
    double totalVolume = 0;
    double totalIntensity = 0;

    for (final workout in workouts) {
      totalDuration += workout.duration;
      totalVolume += workout.volume;
      totalIntensity += workout.intensityAvg;
    }

    return {
      'total_workouts': workouts.length,
      'total_duration': totalDuration,
      'total_volume': totalVolume,
      'average_intensity': workouts.isEmpty ? 0 : totalIntensity / workouts.length,
    };
  }

  // ──────────────────────────────────────────────────────────────────
  // TRANSACTIONAL OPERATIONS (атомарные операции)
  // ──────────────────────────────────────────────────────────────────

  /// Создать тренировку с упражнениями и подходами в одной транзакции
  ///
  /// Если произойдет ошибка на любом этапе, все изменения откатятся.
  /// Длительность и вычисляемые метрики рассчитываются триггерами в БД,
  /// поэтому при создании не нужно передавать `duration`, `intensityAvg` или
  /// `fatigueAvg`.
  ///
  /// Параметры:
  /// - [exercises]: список упражнений с подходами
  ///   Формат: [{'exerciseId': int, 'sets': [{'weight': double, 'reps': int}]}]
  /// - [notes], [createdAt], [completedAt] — необязательны
  ///
  /// Возвращает: ID созданной тренировки
  Future<int> createWorkoutWithExercisesTransaction({
    required List<Map<String, dynamic>> exercises,
    String? notes,
    DateTime? createdAt,
    DateTime? completedAt,
  }) async {
    return transaction(() async {
      // Шаг 1: Создаём тренировку (volume будет рассчитана триггерами)
      final workoutId = await createWorkout(
        notes: notes,
        createdAt: createdAt,
        completedAt: completedAt,
      );

      // Шаг 2: Добавляем упражнения и подходы
      for (final exercise in exercises) {
        final exerciseId = exercise['exerciseId'] as int;
        final sets = exercise['sets'] as List<Map<String, dynamic>>?;

        // Добавляем упражнение к тренировке (volume/intensity/fatigue рассчитываются триггерами)
        final weId = await addExerciseToWorkout(
          workoutId: workoutId,
          exerciseId: exerciseId,
          notes: exercise['notes'] as String?,
        );

        // Добавляем все подходы для этого упражнения
        if (sets != null && sets.isNotEmpty) {
          for (final set in sets) {
            await addSet(
              workoutExerciseId: weId,
              weight: set['weight'] as double,
              reps: set['reps'] as int,
              restTime: set['restTime'] as int?,
              notes: set['notes'] as String?,
            );
          }
        }
      }

      return workoutId;
    });
  }

  /// Добавить несколько подходов за раз (batch операция)
  /// 
  /// Использует транзакцию для обеспечения консистентности
  Future<List<int>> addSetsBatch({
    required int workoutExerciseId,
    required List<Map<String, dynamic>> sets,
  }) async {
    return transaction(() async {
      final ids = <int>[];
      for (final set in sets) {
        final id = await addSet(
          workoutExerciseId: workoutExerciseId,
          weight: set['weight'] as double,
          reps: set['reps'] as int,
          restTime: set['restTime'] as int?,
          notes: set['notes'] as String?,
        );
        ids.add(id);
      }
      return ids;
    });
  }

  /// Удалить тренировку с упражнениями и подходами (каскадное удаление)
  /// 
  /// Удаляет все данные в правильном порядке благодаря транзакции
  Future<void> deleteWorkoutCascadeTransaction(int workoutId) async {
    return transaction(() async {
      // Получаем все упражнения в тренировке
      final exercises = await getExercisesInWorkout(workoutId);

      // Удаляем подходы для каждого упражнения
      for (final exercise in exercises) {
        final sets = await getSetsForExercise(exercise.workoutExerciseId);
        for (final set in sets) {
          await deleteSet(set.setId);
        }
        // Удаляем упражнение
        await removeExerciseFromWorkout(exercise.workoutExerciseId);
      }

      // Удаляем саму тренировку
      await deleteWorkout(workoutId);
    });
  }

  /// Заполняет справочник из каталога, включённого в сборку.
  Future<void> _seedExercises() async {
    final source = await rootBundle.loadString('assets/exercises_v2.json');
    final catalog = jsonDecode(source) as List<dynamic>;
    final rows = [
      for (final entry in catalog.cast<Map<String, dynamic>>())
        ExercisesCompanion.insert(
          name: entry['name'] as String,
          muscleGroup: entry['muscleGroup'] as String,
          type: entry['type'] as String,
        ),
    ];

    await batch((batch) => batch.insertAll(exercises, rows));
  }
}

String _normalizeExerciseName(String value) =>
    value.trim().toLowerCase().replaceAll('ё', 'е');

final DatabaseSetup _configureSearch = (database) {
  database.createFunction(
    functionName: 'normalize_exercise_name',
    deterministic: true,
    directOnly: false,
    function: (arguments) => _normalizeExerciseName(arguments.single as String),
  );
};

NativeDatabase _fileConnection(File file) =>
    NativeDatabase(file, logStatements: true, setup: _configureSearch);

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/workout_app.db');
    return _fileConnection(file);
  });
}

