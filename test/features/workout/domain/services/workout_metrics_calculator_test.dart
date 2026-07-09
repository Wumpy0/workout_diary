import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/features/workout/domain/entities/workout_exercise_entity.dart';
import 'package:workout_app/features/workout/domain/repositories/workout_exercise_repository.dart';

class FakeWorkoutExerciseRepository implements WorkoutExerciseRepository {
  FakeWorkoutExerciseRepository(this._exercises);

  final List<WorkoutExerciseEntity> _exercises;

  @override
  Future<List<WorkoutExerciseEntity>> getExercisesInWorkout(int workoutId) async {
    return _exercises;
  }

  @override
  Stream<List<WorkoutExerciseEntity>> watchExercisesInWorkout(int workoutId) {
    return Stream.value(_exercises);
  }

  @override
  Future<int> addExerciseToWorkout({
    required int workoutId,
    required int exerciseId,
    String? notes,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<int> removeExerciseFromWorkout(int workoutExerciseId) {
    throw UnimplementedError();
  }
}

void main() {
  test('calculates metrics from workout exercises', () async {
    final repository = FakeWorkoutExerciseRepository([
      const WorkoutExerciseEntity(
        workoutExerciseId: 1,
        workoutId: 42,
        exerciseId: 7,
        volume: 100,
        intensityAvg: 4,
        fatigueAvg: 2,
        order: 0,
        sets: null,
      ),
      const WorkoutExerciseEntity(
        workoutExerciseId: 2,
        workoutId: 42,
        exerciseId: 8,
        volume: 50,
        intensityAvg: 6,
        fatigueAvg: 4,
        order: 1,
        sets: null,
      ),
    ]);
  });
}
