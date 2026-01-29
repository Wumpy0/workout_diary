import 'package:drift/drift.dart';

/// Таблица пользователя
/// 
/// Содержит профильные данные пользователя.
@DataClassName('UserData')
class Users extends Table {
  /// Уникальный идентификатор
  IntColumn get userId => integer().autoIncrement()();

  /// Имя пользователя
  TextColumn get name => text()();

  /// Email (уникальный)
  TextColumn get email => text().unique()();

  /// Хэш пароля (для будущей авторизации)
  TextColumn get passwordHash => text().withDefault(const Constant(''))();

  /// Дата рождения
  DateTimeColumn get birthDate => dateTime().nullable()();

  /// Пол (M/F)
  TextColumn get gender => text().nullable()();

  /// Рост в сантиметрах
  RealColumn get height => real().nullable()();

  /// Дата создания аккаунта
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Дата последнего обновления
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
