class ExerciseSearchCriteria {
  final String query;
  final String? muscleGroup;
  final String? type;

  const ExerciseSearchCriteria({
    this.query = '',
    this.muscleGroup,
    this.type,
  });

  @override
  bool operator ==(Object other) =>
      other is ExerciseSearchCriteria &&
      other.query == query &&
      other.muscleGroup == muscleGroup &&
      other.type == type;

  @override
  int get hashCode => Object.hash(query, muscleGroup, type);
}