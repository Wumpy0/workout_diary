import 'package:drift/drift.dart';
import 'workout_table.dart';
import 'exercise_table.dart';

/// Таблица упражнений в тренировке
/// 
/// Связывает конкретное упражнение с конкретной тренировкой.
/// Один тренировке может быть много упражнений.
@DataClassName('WorkoutExerciseData')
class WorkoutExercises extends Table {
  /// Уникальный идентификатор
  IntColumn get workoutExerciseId => integer().autoIncrement()();

  /// ID тренировки (внешний ключ)
  IntColumn get workoutId => integer().references(Workouts, #workoutId)();

  /// ID упражнения (внешний ключ)
  IntColumn get exerciseId => integer().references(Exercises, #exerciseId)();

  /// Общий объём упражнения (в кг или условных единицах)
  RealColumn get volume => real().withDefault(const Constant(0))();

  /// Средняя интенсивность для этого упражнения (0-100)
  RealColumn get intensityAvg => real().withDefault(const Constant(0))();

  /// Среднее утомление от этого упражнения (0-100)
  RealColumn get fatigueAvg => real().withDefault(const Constant(0))();

  /// Примечания к упражнению
  TextColumn get notes => text().withDefault(const Constant(''))();

  /// Дата создания
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
