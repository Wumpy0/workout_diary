import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../../sets/domain/entities/set_entity.dart';
import '../../../workout/domain/entities/workout_entity.dart';
import '../../../workout/domain/entities/workout_exercise_entity.dart';
import '../../domain/entities/workout_details.dart';
import '../../domain/providers/history_domain_providers.dart';

final workoutEditProvider = NotifierProvider.autoDispose
    .family<WorkoutEditController, WorkoutEntity, WorkoutEntity>(
        WorkoutEditController.new);

class WorkoutEditController
    extends AutoDisposeFamilyNotifier<WorkoutEntity, WorkoutEntity> {
  // У повторов одного упражнения до сохранения нет ID из БД.
  final _keys = Expando<Object>();

  Object keyFor(WorkoutExerciseEntity entry) {
    return entry.workoutExerciseId ?? (_keys[entry] ??= Object());
  }

  @override
  WorkoutEntity build(WorkoutEntity original) {
    return original;
  }

  void addExercise(ExerciseEntity exercise, SetEntity first) {
    state = state.copyWith(workoutExercises: [
      ...state.entries,
      WorkoutExerciseEntity(
          workoutId: state.workoutId,
          exerciseId: exercise.exerciseId,
          exercise: exercise,
          sets: [first])
    ]);
  }

  void changeSet(WorkoutExerciseEntity entry, int? index, SetEntity? next) {
    final sets = [...entry.loadedSets];
    if (index == null) {
      if (next == null) return;
      sets.add(next);
    } else if (next == null) {
      sets.removeAt(index);
    } else {
      sets[index] = next;
    }
    final entries = [...state.entries];
    if (sets.isEmpty) {
      entries.remove(entry);
    } else {
      final updated = entry.copyWith(sets: sets);
      if (entry.workoutExerciseId == null) _keys[updated] = keyFor(entry);
      entries[entries.indexOf(entry)] = updated;
    }
    state = state.copyWith(workoutExercises: entries);
  }

  Future<void> save() {
    return ref.read(saveWorkoutEditsUseCaseProvider)(arg, state);
  }
}
