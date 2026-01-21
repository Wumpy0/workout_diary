/// Модель данных Exercise для использования в приложении
/// 
/// Представляет упражнение из справочника.
class ExerciseModel {
  final int exerciseId;
  final String name;
  final String muscleGroup;
  final String type;
  final String? description;
  final DateTime createdAt;

  const ExerciseModel({
    required this.exerciseId,
    required this.name,
    required this.muscleGroup,
    required this.type,
    this.description,
    required this.createdAt,
  });

  /// Конвертировать в JSON
  Map<String, dynamic> toJson() => {
    'exercise_id': exerciseId,
    'name': name,
    'muscle_group': muscleGroup,
    'type': type,
    'description': description,
    'created_at': createdAt.toIso8601String(),
  };

  /// Из JSON
  factory ExerciseModel.fromJson(Map<String, dynamic> json) => ExerciseModel(
    exerciseId: json['exercise_id'] as int,
    name: json['name'] as String,
    muscleGroup: json['muscle_group'] as String,
    type: json['type'] as String,
    description: json['description'] as String?,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  /// Копировать с изменениями
  ExerciseModel copyWith({
    int? exerciseId,
    String? name,
    String? muscleGroup,
    String? type,
    String? description,
    DateTime? createdAt,
  }) =>
    ExerciseModel(
      exerciseId: exerciseId ?? this.exerciseId,
      name: name ?? this.name,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      type: type ?? this.type,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );

  @override
  String toString() => 'ExerciseModel(id: $exerciseId, name: $name, muscle: $muscleGroup)';
}
