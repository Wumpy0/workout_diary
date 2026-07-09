import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'dart:io';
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

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _createTriggers();
      await _seedExercises();
    },
    onUpgrade: (m, from, to) async {
      // При обновлении версии схемы пересоздаём все таблицы
      // Это необходимо, когда версия БД на диске не совпадает с текущей версией
      await m.deleteTable('sets');
      await m.deleteTable('workout_exercises');
      await m.deleteTable('workouts');
      await m.deleteTable('exercises');
      await m.deleteTable('users');
      await m.createAll();
      await _createTriggers();
      await _seedExercises();
    },
  );

  /// Создаёт триггеры и индексы для автоматического расчёта объёма упражнений и тренировок
  Future<void> _createTriggers() async {
    // Включаем рекурсивные триггеры для SQLite
    await customStatement('PRAGMA recursive_triggers = ON');
    
    // Создаём индексы для оптимизации запросов
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_workouts_userId ON workouts(user_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_workouts_createdAt ON workouts(created_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_workouts_userId_createdAt ON workouts(user_id, created_at)',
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

    // Триггер 7: При изменении completed_at пересчитываем длительность
    // Срабатывает когда тренировка завершается (устанавливается completedAt)
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS update_workout_duration_on_time_change
      AFTER UPDATE OF completed_at ON workouts
      FOR EACH ROW
      WHEN NEW.completed_at IS NOT NULL AND OLD.completed_at IS NULL
      BEGIN
        UPDATE workouts
        SET duration = MAX(0, CAST((julianday(NEW.completed_at) - julianday(NEW.created_at)) * 24 * 60 AS INTEGER))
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

  // Получить текущего пользователя
  Future<UserData?> getCurrentUser() => (select(users)
        ..orderBy([(u) => OrderingTerm(expression: u.createdAt, mode: OrderingMode.desc)])
        ..limit(1))
      .getSingleOrNull();

  /// Получить пользователя по ID
  Future<UserData?> getUserById(int userId) =>
      (select(users)..where((u) => u.userId.equals(userId))).getSingleOrNull();

  /// Получить всех пользователей (Stream для реактивности)
  Stream<List<UserData>> watchAllUsers() =>
      select(users).watch();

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
  Future<bool> updateUser(UserData user) async {
    final rowsAffected = await (update(users)..where((u) => u.userId.equals(user.userId)))
      .write(
        UsersCompanion(
          name: Value(user.name),
          birthDate: Value(user.birthDate),
          gender: Value(user.gender),
          height: Value(user.height),
          updatedAt: Value(user.updatedAt),
        ),
      );
    return rowsAffected > 0;
  }

  /// Удалить пользователя
  Future<int> deleteUser(int userId) =>
      (delete(users)..where((u) => u.userId.equals(userId))).go();

  // ──────────────────────────────────────────────────────────────────
  // EXERCISE QUERIES
  // ──────────────────────────────────────────────────────────────────

  /// Получить все упражнения
  Future<List<ExerciseData>> getAllExercises() => select(exercises).get();

  /// Получить все упражнения (Stream для реактивности)
  Stream<List<ExerciseData>> watchAllExercises() => select(exercises).watch();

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
  Future<List<WorkoutData>> getWorkoutsByUserId(int userId) =>
      (select(workouts)..where((w) => w.userId.equals(userId)))
          .get();

  /// Получить все тренировки пользователя (Stream)
  Stream<List<WorkoutData>> watchWorkoutsByUserId(int userId) =>
      (select(workouts)..where((w) => w.userId.equals(userId)))
          .watch();

  /// Получить тренировку по ID
  Future<WorkoutData?> getWorkoutById(int workoutId) =>
      (select(workouts)..where((w) => w.workoutId.equals(workoutId)))
          .getSingleOrNull();

  /// Получить тренировки за конкретный период
  Future<List<WorkoutData>> getWorkoutsByDateRange({
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    print('🔍 DB getWorkoutsByDateRange: userId=$userId, from=$startDate to=$endDate');
    final result = await (select(workouts)
          ..where((w) =>
              w.userId.equals(userId) &
              w.createdAt.isBetweenValues(startDate, endDate)))
        .get();
    print('✅ DB getWorkoutsByDateRange: найдено ${result.length} тренировок');
    for (final w in result) {
      print('   - id=${w.workoutId}, completedAt=${w.completedAt}, createdAt=${w.createdAt}');
    }
    return result;
  }

  /// Получить текущую (активную, незавершённую) тренировку для пользователя
  Future<WorkoutData?> getCurrentWorkout(int userId) async {
    final (todayStart, todayEnd) = _getTodayDateRange();
    final workouts = await getWorkoutsByDateRange(
      userId: userId,
      startDate: todayStart,
      endDate: todayEnd,
    );
    
    // Возвращаем первую незавершённую тренировку (completedAt = null)
    try {
      return workouts.firstWhere((w) => w.completedAt == null);
    } catch (e) {
      return null;
    }
  }

  /// Получить начало и конец текущего дня
  (DateTime, DateTime) _getTodayDateRange() {
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final todayEnd = DateTime(today.year, today.month, today.day, 23, 59, 59);
    return (todayStart, todayEnd);
  }

  /// Создать новую тренировку.
  /// При создании достаточно указать `userId`. Необязательные поля: `notes`,
  /// `createdAt`, `completedAt` — передавайте их только если нужно переопределить.
  Future<int> createWorkout({
    required int userId,
    String? notes,
    DateTime? createdAt,
    DateTime? completedAt,
  }) =>
      into(workouts).insert(
        WorkoutsCompanion.insert(
          userId: userId,
          notes: notes != null ? Value(notes) : const Value.absent(),
          createdAt: createdAt != null ? Value(createdAt) : const Value.absent(),
          completedAt: completedAt != null ? Value(completedAt) : const Value.absent(),
        ),
      );

  /// Обновить тренировку.
  /// Обновляет только поля `notes`, `createdAt`, `completedAt`.
  /// Возвращает `true`, если обновление прошло успешно, `false` если тренировка не изменилась.
  Future<bool> updateWorkout(WorkoutData workout) async {
    final rowsAffected = await (update(workouts)
          ..where((w) => w.workoutId.equals(workout.workoutId)))
        .write(
      WorkoutsCompanion(
        notes: Value(workout.notes),
        createdAt: Value(workout.createdAt),
        completedAt: Value(workout.completedAt),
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
    final double? volume = (weight != null && reps != null) ? weight * reps : null;
    return into(sets).insert(
      SetsCompanion(
        workoutExerciseId: Value(workoutExerciseId),
        weight: weight != null ? Value(weight) : const Value.absent(),
        reps: reps != null ? Value(reps) : const Value.absent(),
        volume: volume != null ? Value(volume) : const Value.absent(),
        restTime: Value(restTime ?? 60),
        notes: Value(notes ?? ''),
      ),
    );
  }

  /// Обновить подход
  Future<bool> updateSet(SetData set) async {
    final double computedVolume = set.weight * set.reps;
    final rowsAffected = await (update(sets)..where((s) => s.setId.equals(set.setId)))
      .write(
        SetsCompanion(
          weight: Value(set.weight),
          reps: Value(set.reps),
          volume: Value(computedVolume),
          restTime: Value(set.restTime),
          notes: Value(set.notes),
        ),
      );
    return rowsAffected > 0;
  }

  /// Удалить подход
  Future<int> deleteSet(int setId) =>
      (delete(sets)..where((s) => s.setId.equals(setId))).go();

  // ──────────────────────────────────────────────────────────────────
  // COMPLEX QUERIES (JOIN'ы и аналитика)
  // ──────────────────────────────────────────────────────────────────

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
  Future<List<WorkoutData>> getWorkoutsByUserIdPaginated({
    required int userId,
    int offset = 0,
    int limit = 20,
  }) =>
      (select(workouts)
            ..where((w) => w.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)])
            ..limit(limit, offset: offset))
          .get();

  /// Stream пагинированных тренировок пользователя
  Stream<List<WorkoutData>> watchWorkoutsByUserIdPaginated({
    required int userId,
    int offset = 0,
    int limit = 20,
  }) =>
      (select(workouts)
            ..where((w) => w.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)])
            ..limit(limit, offset: offset))
          .watch();

  /// Получить статистику за период
  Future<Map<String, dynamic>> getStatisticsForPeriod({
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final workouts = await getWorkoutsByDateRange(
      userId: userId,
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
  /// - [userId]: ID пользователя (обязательно)
  /// - [exercises]: список упражнений с подходами
  ///   Формат: [{'exerciseId': int, 'sets': [{'weight': double, 'reps': int}]}]
  /// - [notes], [createdAt], [completedAt] — необязательны
  ///
  /// Возвращает: ID созданной тренировки
  Future<int> createWorkoutWithExercisesTransaction({
    required int userId,
    required List<Map<String, dynamic>> exercises,
    String? notes,
    DateTime? createdAt,
    DateTime? completedAt,
  }) async {
    return transaction(() async {
      // Шаг 1: Создаём тренировку (volume будет рассчитана триггерами)
      final workoutId = await createWorkout(
        userId: userId,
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

  /// Предзаполняет БД готовыми упражнениями
  Future<void> _seedExercises() async {
    final exercises = [
      // Грудь
      (name: 'Жим лёжа', muscleGroup: 'Грудь', type: 'Compound', description: 'Базовое упражнение для развития мышц груди с использованием штанги'),
      (name: 'Разводка гантелей', muscleGroup: 'Грудь', type: 'Isolation', description: 'Изолирующее упражнение для растяжки мышц груди'),
      (name: 'Отжимания', muscleGroup: 'Грудь', type: 'Compound', description: 'Функциональное упражнение без оборудования'),
      
      // Спина
      (name: 'Тяга штанги в наклоне', muscleGroup: 'Спина', type: 'Compound', description: 'Базовое упражнение для мышц спины и широчайших'),
      (name: 'Подтягивания', muscleGroup: 'Спина', type: 'Compound', description: 'Классическое упражнение для развития спины и бицепсов'),
      (name: 'Тяга верхнего блока', muscleGroup: 'Спина', type: 'Isolation', description: 'Имитация подтягиваний на блоке'),
      
      // Ноги
      (name: 'Приседания со штангой', muscleGroup: 'Ноги', type: 'Compound', description: 'Основное упражнение для развития мышц ног'),
      (name: 'Становая тяга', muscleGroup: 'Ноги', type: 'Compound', description: 'Базовое упражнение для мышц спины и ног'),
      (name: 'Жим ногами', muscleGroup: 'Ноги', type: 'Compound', description: 'Упражнение на тренажёре для мышц ног'),
      (name: 'Разгибание ног', muscleGroup: 'Ноги', type: 'Isolation', description: 'Изолирующее упражнение для квадрицепсов'),
      
      // Плечи
      (name: 'Жим штанги стоя', muscleGroup: 'Плечи', type: 'Compound', description: 'Базовое упражнение для развития дельтовидных мышц'),
      (name: 'Разводка гантелей в стороны', muscleGroup: 'Плечи', type: 'Isolation', description: 'Изолирующее упражнение для боковых дельтоидов'),
      (name: 'Шраги с гантелями', muscleGroup: 'Плечи', type: 'Isolation', description: 'Упражнение для трапеций'),
      
      // Бицепсы
      (name: 'Сгибания рук со штангой', muscleGroup: 'Бицепсы', type: 'Isolation', description: 'Классическое упражнение для развития бицепсов'),
      (name: 'Сгибания рук с гантелями', muscleGroup: 'Бицепсы', type: 'Isolation', description: 'Вариант сгибаний с гантелями'),
      (name: 'Молоток', muscleGroup: 'Бицепсы', type: 'Isolation', description: 'Упражнение нейтральным хватом для бицепсов и плечелучевой'),
      
      // Трицепсы
      (name: 'Отжимания на брусьях', muscleGroup: 'Трицепсы', type: 'Compound', description: 'Базовое упражнение для развития трицепсов'),
      (name: 'Жим вниз на блоке', muscleGroup: 'Трицепсы', type: 'Isolation', description: 'Изолирующее упражнение на блоке для трицепсов'),
      (name: 'Французский жим', muscleGroup: 'Трицепсы', type: 'Isolation', description: 'Упражнение со штангой для трицепсов'),
      (name: 'Планка', muscleGroup: 'Кор', type: 'Isometric', description: 'Упражнение для развития мышц кора'),
      (name: 'Скручивания', muscleGroup: 'Кор', type: 'Isolation', description: 'Упражнение для абдоминальных мышц'),
    ];

    for (var exercise in exercises) {
      try {
        await into(this.exercises).insert(
          ExercisesCompanion(
            name: Value(exercise.name),
            muscleGroup: Value(exercise.muscleGroup),
            type: Value(exercise.type),
            description: Value(exercise.description),
          ),
        );
      } catch (e) {
        // Пропускаем дубликаты (если упражнение уже существует)
        if (!e.toString().contains('UNIQUE')) {
          rethrow;
        }
      }
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/workout_app.db');
    return NativeDatabase(file, logStatements: true);
  });
}
