import '../../../../core/database/app_database.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';

/// Репозиторий для работы с пользователями
class UserRepositoryImpl implements UserRepository {
  final AppDatabase _database;

  UserRepositoryImpl({required AppDatabase database}) : _database = database;

  @override
  Future<UserEntity?> getCurrentUser() async {
    final userData = await _database.getCurrentUser();
    return userData != null ? _userDataToEntity(userData) : null;
  }

  @override
  Future<int> createUser({
    required String name,
    DateTime? birthDate,
    String? gender,
    double? height,
    double? weight,
  }) {
    return _database.createUser(
      name: name,
      birthDate: birthDate,
      gender: gender,
      height: height,
      weight: weight,
    );
  }

  @override
  Future<bool> updateUser(UserEntity user) {
    return _database.updateUser(
      name: user.name,
      birthDate: user.birthDate,
      gender: user.gender,
      height: user.height,
      weight: user.weight,
    );
  }

  UserEntity _userDataToEntity(UserData userData) {
    return UserEntity(
      name: userData.name,
      birthDate: userData.birthDate,
      gender: userData.gender,
      height: userData.height,
      weight: userData.weight,
      createdAt: userData.createdAt,
    );
  }
}
