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
/// Использует Drift (ранее Moor) для работы с SQLite.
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

  // ──────────────────────────────────────────────────────────────────
  // USER QUERIES
  // ──────────────────────────────────────────────────────────────────

  /// Получить пользователя по ID
  Future<UserData?> getUserById(int userId) =>
      (select(users)..where((u) => u.userId.equals(userId))).getSingleOrNull();

  /// Получить пользователя по email
  Future<UserData?> getUserByEmail(String email) =>
      (select(users)..where((u) => u.email.equals(email))).getSingleOrNull();

  /// Получить всех пользователей (Stream для реактивности)
  Stream<List<UserData>> watchAllUsers() =>
      select(users).watch();

  /// Создать нового пользователя
  Future<int> createUser({
    required String name,
    required String email,
    String? passwordHash,
    DateTime? birthDate,
    String? gender,
    double? height,
  }) =>
      into(users).insert(
        UsersCompanion(
          name: Value(name),
          email: Value(email),
          passwordHash: Value(passwordHash ?? ''),
          birthDate: Value(birthDate),
          gender: Value(gender),
          height: Value(height),
        ),
      );

  /// Обновить пользователя
  Future<bool> updateUser(UserData user) => update(users).replace(user);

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
  }) =>
      (select(workouts)
            ..where((w) =>
                w.userId.equals(userId) &
                w.date.isBetweenValues(startDate, endDate)))
          .get();

  /// Создать новую тренировку
  Future<int> createWorkout({
    required int userId,
    required DateTime date,
    required int duration,
    int? avgHeartRate,
    String? notes,
    double? volume,
    double? intensityAvg,
    double? fatigueAvg,
  }) =>
      into(workouts).insert(
        WorkoutsCompanion(
          userId: Value(userId),
          date: Value(date),
          duration: Value(duration),
          avgHeartRate: Value(avgHeartRate),
          notes: Value(notes ?? ''),
          volume: Value(volume ?? 0),
          intensityAvg: Value(intensityAvg ?? 0),
          fatigueAvg: Value(fatigueAvg ?? 0),
        ),
      );

  /// Обновить тренировку
  Future<bool> updateWorkout(WorkoutData workout) =>
      update(workouts).replace(workout);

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
            ..where((we) => we.workoutId.equals(workoutId)))
          .get();

  /// Получить все упражнения в тренировке (Stream)
  Stream<List<WorkoutExerciseData>> watchExercisesInWorkout(int workoutId) =>
      (select(workoutExercises)
            ..where((we) => we.workoutId.equals(workoutId)))
          .watch();

  /// Создать связь упражнения с тренировкой
  Future<int> addExerciseToWorkout({
    required int workoutId,
    required int exerciseId,
    double? volume,
    double? intensityAvg,
    double? fatigueAvg,
    String? notes,
  }) =>
      into(workoutExercises).insert(
        WorkoutExercisesCompanion(
          workoutId: Value(workoutId),
          exerciseId: Value(exerciseId),
          volume: Value(volume ?? 0),
          intensityAvg: Value(intensityAvg ?? 0),
          fatigueAvg: Value(fatigueAvg ?? 0),
          notes: Value(notes ?? ''),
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
      (select(sets)..where((s) => s.workoutExerciseId.equals(workoutExerciseId)))
          .get();

  /// Получить все подходы упражнения (Stream)
  Stream<List<SetData>> watchSetsForExercise(int workoutExerciseId) =>
      (select(sets)
            ..where((s) => s.workoutExerciseId.equals(workoutExerciseId)))
          .watch();

  /// Добавить подход
  Future<int> addSet({
    required int workoutExerciseId,
    required double weight,
    required int reps,
    int? restTime,
    String? notes,
  }) =>
      into(sets).insert(
        SetsCompanion(
          workoutExerciseId: Value(workoutExerciseId),
          weight: Value(weight),
          reps: Value(reps),
          restTime: Value(restTime ?? 60),
          notes: Value(notes ?? ''),
        ),
      );

  /// Обновить подход
  Future<bool> updateSet(SetData set) => update(sets).replace(set);

  /// Удалить подход
  Future<int> deleteSet(int setId) =>
      (delete(sets)..where((s) => s.setId.equals(setId))).go();

  // ──────────────────────────────────────────────────────────────────
  // COMPLEX QUERIES (JOIN'ы и аналитика)
  // ──────────────────────────────────────────────────────────────────

  /// Получить полную информацию о тренировке с упражнениями и подходами
  /// Это сложный запрос, но очень полезный
  Future<Map<String, dynamic>> getCompleteWorkout(int workoutId) async {
    final workout = await getWorkoutById(workoutId);
    if (workout == null) return {};

    final exercisesList = <Map<String, dynamic>>[];
    final workoutExercisesList = await getExercisesInWorkout(workoutId);

    for (final we in workoutExercisesList) {
      final exercise = await getExerciseById(we.exerciseId);
      final setsList = await getSetsForExercise(we.workoutExerciseId);

      exercisesList.add({
        'workout_exercise_id': we.workoutExerciseId,
        'exercise': exercise,
        'volume': we.volume,
        'intensity_avg': we.intensityAvg,
        'fatigue_avg': we.fatigueAvg,
        'sets': setsList,
      });
    }

    return {
      'workout': workout,
      'exercises': exercisesList,
    };
  }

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
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/workout_app.db');
    return NativeDatabase(file, logStatements: true);
  });
}
