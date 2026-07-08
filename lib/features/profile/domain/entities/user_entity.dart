/// Сущность пользователя (Domain layer)
class UserEntity {
  final int userId;
  final String name;
  final DateTime? birthDate;
  final String? gender;
  final double? height;
  final DateTime createdAt;

  const UserEntity({
    required this.userId,
    required this.name,
    this.birthDate,
    this.gender,
    this.height,
    required this.createdAt,
  });

  UserEntity copyWith({
      int? userId,
      String? name,
      DateTime? birthDate,
      String? gender,
      double? height,
      DateTime? createdAt,
    }) =>
      UserEntity(
        userId: userId ?? this.userId,
        name: name ?? this.name,
        birthDate: birthDate ?? this.birthDate,
        gender: gender ?? this.gender,
        height: height ?? this.height,
        createdAt: createdAt ?? this.createdAt,
    );

  @override
  String toString() => 'UserEntity(id: $userId, name: $name';
}
