import 'package:drift/drift.dart';

/// Таблица тренировки
///
/// Содержит информацию о каждой тренировке пользователя.
@DataClassName('WorkoutData')
class Workouts extends Table {
  /// Уникальный идентификатор
  IntColumn get workoutId => integer().autoIncrement()();

  /// Общий объём (в кг или условных единицах)
  RealColumn get volume => real().withDefault(const Constant(0))();

  /// Средняя интенсивность уникальных упражнений в процентах
  RealColumn get intensityAvg => real().withDefault(const Constant(0))();

  /// Дата создания записи в БД
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Дата завершения тренировки (null если тренировка не завершена)
  DateTimeColumn get completedAt => dateTime().nullable()();
}
