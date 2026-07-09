class ExerciseException implements Exception {
  final String message;

  ExerciseException(this.message);

  @override
  String toString() => message;
}
