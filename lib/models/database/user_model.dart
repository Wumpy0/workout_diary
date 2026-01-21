/// Модель данных User для использования в приложении
/// 
/// Используется для работы с данными пользователя на уровне бизнес-логики.
/// Отличается от UserData (которую генерирует Drift) более удобным интерфейсом.
class UserModel {
  final int userId;
  final String name;
  final String email;
  final DateTime? birthDate;
  final String? gender;
  final double? height;
  final DateTime createdAt;

  const UserModel({
    required this.userId,
    required this.name,
    required this.email,
    this.birthDate,
    this.gender,
    this.height,
    required this.createdAt,
  });

  /// Конвертировать в JSON
  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'name': name,
    'email': email,
    'birth_date': birthDate?.toIso8601String(),
    'gender': gender,
    'height': height,
    'created_at': createdAt.toIso8601String(),
  };

  /// Из JSON
  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    userId: json['user_id'] as int,
    name: json['name'] as String,
    email: json['email'] as String,
    birthDate: json['birth_date'] != null 
      ? DateTime.parse(json['birth_date'] as String)
      : null,
    gender: json['gender'] as String?,
    height: json['height'] as double?,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  /// Копировать с изменениями
  UserModel copyWith({
    int? userId,
    String? name,
    String? email,
    DateTime? birthDate,
    String? gender,
    double? height,
    DateTime? createdAt,
  }) =>
    UserModel(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      createdAt: createdAt ?? this.createdAt,
    );

  @override
  String toString() => 'UserModel(id: $userId, name: $name, email: $email)';
}
