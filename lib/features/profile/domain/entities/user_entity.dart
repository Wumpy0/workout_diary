/// Сущность пользователя (Domain layer)
class UserEntity {
  final String name;
  final DateTime? birthDate;
  final String? gender;
  final double? height;
  final DateTime createdAt;

  const UserEntity({
    required this.name,
    this.birthDate,
    this.gender,
    this.height,
    required this.createdAt,
  });

  UserEntity copyWith({
      String? name,
      DateTime? birthDate,
      String? gender,
      double? height,
      DateTime? createdAt,
    }) =>
      UserEntity(
        name: name ?? this.name,
        birthDate: birthDate ?? this.birthDate,
        gender: gender ?? this.gender,
        height: height ?? this.height,
        createdAt: createdAt ?? this.createdAt,
    );

  @override
  String toString() => 'UserEntity(name: $name)';
}
