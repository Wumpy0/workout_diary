import 'package:drift/drift.dart';
import 'user_table.dart';

/// Таблица тренировки
/// 
/// Содержит информацию о каждой тренировке пользователя.
@DataClassName('WorkoutData')
class Workouts extends Table {
  /// Уникальный идентификатор
  IntColumn get workoutId => integer().autoIncrement()();

  /// ID пользователя (внешний ключ)
  IntColumn get userId => integer().references(Users, #userId)();

  /// Дата и время тренировки
  DateTimeColumn get date => dateTime()();

  /// Длительность в минутах
  IntColumn get duration => integer()();

  /// Средний пульс (nullable, пока нет интеграции с датчиками)
  IntColumn get avgHeartRate => integer().nullable()();

  /// Примечания к тренировке
  TextColumn get notes => text().withDefault(const Constant(''))();

  /// Общий объём (в кг или условных единицах)
  RealColumn get volume => real().withDefault(const Constant(0))();

  /// Средняя интенсивность (0-100)
  RealColumn get intensityAvg => real().withDefault(const Constant(0))();

  /// Среднее утомление (0-100)
  RealColumn get fatigueAvg => real().withDefault(const Constant(0))();

  /// Дата создания записи в БД
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Дата завершения тренировки (null если тренировка не завершена)
  DateTimeColumn get completedAt => dateTime().nullable()();
}
