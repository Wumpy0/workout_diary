import '../entities/user_entity.dart';

abstract class UserRepository {
  /// Получить текущего пользователя
  Future<UserEntity?> getCurrentUser();
  
  /// Создать нового пользователя
  Future<int> createUser({
    required String name,
    DateTime? birthDate,
    String? gender,
    double? height,
    double? weight,
  });

  /// Обновить данные пользователя
  Future<bool> updateUser(UserEntity user);
}
