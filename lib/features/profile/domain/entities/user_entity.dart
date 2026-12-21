/// Сущность пользователя (Domain layer)
class UserEntity {
  final String name;
  final DateTime? birthDate;
  final String? gender;
  final double? height;
  final double? weight;
  final DateTime createdAt;

  const UserEntity({
    required this.name,
    this.birthDate,
    this.gender,
    this.height,
    this.weight,
    required this.createdAt,
  });

  double? get bmi {
    final cm = height;
    final kg = weight;
    if (cm == null ||
        kg == null ||
        !cm.isFinite ||
        !kg.isFinite ||
        cm <= 0 ||
        kg <= 0) {
      return null;
    }
    final meters = cm / 100;
    return kg / (meters * meters);
  }

  UserEntity copyWith({
    String? name,
    DateTime? birthDate,
    String? gender,
    double? height,
    double? weight,
    DateTime? createdAt,
  }) {
    return UserEntity(
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'UserEntity(name: $name)';
}
