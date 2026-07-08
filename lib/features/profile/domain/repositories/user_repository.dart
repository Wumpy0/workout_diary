import '../entities/user_entity.dart';

abstract class UserRepository {
  /// Получить текущего пользователя
  Future<UserEntity?> getCurrentUser();
  
  /// Получить пользователя по ID
  Future<UserEntity?> getUserById(int userId);

  /// Следить за изменениями всех пользователей в реальном времени
  Stream<List<UserEntity>> watchAllUsers();

  /// Создать нового пользователя
  Future<int> createUser({
    required String name,
    DateTime? birthDate,
    String? gender,
    double? height,
  });

  /// Обновить данные пользователя
  Future<bool> updateUser(UserEntity user);

  /// Удалить пользователя по ID
  Future<int> deleteUser(int userId);
}