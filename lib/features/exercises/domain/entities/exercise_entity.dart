/// Сущность упражнения (Domain layer)
class ExerciseEntity {
  final int exerciseId;
  final String name;
  final String muscleGroup;
  final String type;
  final String? description;
  final DateTime createdAt;

  const ExerciseEntity({
    required this.exerciseId,
    required this.name,
    required this.muscleGroup,
    required this.type,
    this.description,
    required this.createdAt,
  });

  @override
  String toString() => 'ExerciseEntity(id: $exerciseId, name: $name, muscle: $muscleGroup)';
}
