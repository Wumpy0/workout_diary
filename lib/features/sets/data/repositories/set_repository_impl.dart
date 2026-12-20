import '../../../../core/database/app_database.dart';
import '../../domain/entities/set_entity.dart';
import '../../domain/repositories/set_repository.dart';

class SetRepositoryImpl implements SetRepository {
  final AppDatabase _database;

  SetRepositoryImpl({required AppDatabase database}) : _database = database;

  @override
  Future<List<SetEntity>> getSetsForExercise(int workoutExerciseId) async {
    final sets = await _database.getSetsForExercise(workoutExerciseId);
    return sets.map(_setDataToEntity).toList();
  }

  @override
  Stream<List<SetEntity>> watchSetsForExercise(int workoutExerciseId) =>
      _database.watchSetsForExercise(workoutExerciseId).map(
            (sets) => sets.map(_setDataToEntity).toList(),
          );

  @override
  Future<int> addSetToExercise({
    required int workoutExerciseId,
    double? weight,
    int? reps,
    int? restTime,
    String? notes,
  }) =>
      _database.addSet(
        workoutExerciseId: workoutExerciseId,
        weight: weight,
        reps: reps,
        restTime: restTime,
        notes: notes,
      );

  @override
  Future<bool> updateSet(SetEntity set) =>
      _database.updateSet(_entityToSetData(set));

  @override
  Future<int> deleteSet(int setId) {
    return _database.deleteActiveSet(setId);
  }

  /// Преобразовать SetData из БД в SetEntity
  SetEntity _setDataToEntity(SetData data) => SetEntity(
        setId: data.setId,
        workoutExerciseId: data.workoutExerciseId,
        weight: data.weight,
        reps: data.reps,
        volume: data.volume,
        restTime: data.restTime,
        notes: data.notes,
        order: data.order,
      );

  /// Преобразовать SetEntity в SetData для БД
  SetData _entityToSetData(SetEntity entity) => SetData(
        setId: entity.setId,
        workoutExerciseId: entity.workoutExerciseId,
        weight: entity.weight,
        reps: entity.reps,
        volume: entity.volume,
        restTime: entity.restTime,
        notes: entity.notes,
        order: entity.order,
      );
}
