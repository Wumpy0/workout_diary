import '../entities/set_entity.dart';

abstract class SetRepository {
  /// Получить все подходы упражнения
  Future<List<SetEntity>> getSetsForExercise(int workoutExerciseId);

  /// Получить все подходы упражнения (Stream)
  Stream<List<SetEntity>> watchSetsForExercise(int workoutExerciseId);

  /// Добавить подход
  Future<int> addSetToExercise({
    required int workoutExerciseId,
    double? weight,
    int? reps,
    int? restTime,
    String? notes,
  });

  /// Обновить подход
  Future<bool> updateSet(SetEntity set);

  /// Удалить подход активной тренировки и оставшиеся пустыми записи упражнения и тренировки
  Future<int> deleteSet(int setId);
}
