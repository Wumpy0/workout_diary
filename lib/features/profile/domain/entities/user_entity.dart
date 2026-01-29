/// Сущность пользователя (Domain layer)
class UserEntity {
  final int userId;
  final String name;
  final String email;
  final DateTime? birthDate;
  final String? gender;
  final double? height;
  final DateTime createdAt;

  const UserEntity({
    required this.userId,
    required this.name,
    required this.email,
    this.birthDate,
    this.gender,
    this.height,
    required this.createdAt,
  });

  @override
  String toString() => 'UserEntity(id: $userId, name: $name, email: $email)';
}
