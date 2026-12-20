import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../../exercises/presentation/providers/exercise_presentation_providers.dart';
import '../../../sets/domain/entities/set_entity.dart';
import '../../domain/entities/workout_entity.dart';
import '../../domain/entities/workout_exercise_entity.dart';
import 'expandable_exercise_widget.dart';

class WorkoutSessionView extends ConsumerStatefulWidget {
  const WorkoutSessionView(
      {super.key,
      required this.workout,
      required this.onOpenForm,
      required this.onDelete});
  final WorkoutEntity workout;
  final void Function(ExerciseEntity, WorkoutExerciseEntity, SetEntity?)
      onOpenForm;
  final ValueChanged<SetEntity> onDelete;

  @override
  ConsumerState<WorkoutSessionView> createState() {
    return _WorkoutSessionViewState();
  }
}

class _WorkoutSessionViewState extends ConsumerState<WorkoutSessionView> {
  final _expanded = <int>{};

  @override
  Widget build(BuildContext context) {
    final items =
        widget.workout.workoutExercises ?? const <WorkoutExerciseEntity>[];
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final id = item.workoutExerciseId;
        final provider = getExerciseByIdProvider(item.exerciseId);
        return Consumer(
            key: ValueKey(id),
            builder: (context, ref, child) {
              return ref.watch(provider).when(
                    loading: () => const SizedBox(
                        height: 75,
                        child: Center(child: CircularProgressIndicator())),
                    error: (_, stack) => TextButton(
                        onPressed: () => ref.invalidate(provider),
                        child: const Text(
                            'Не удалось загрузить упражнение. Повторить')),
                    data: (exercise) {
                      if (exercise == null) {
                        return const Text('Упражнение не найдено');
                      }
                      return ExpandableExerciseWidget(
                        exercise: exercise,
                        sets: item.sets ?? const [],
                        expanded: _expanded.contains(id),
                        onToggle: () => setState(() {
                          if (!_expanded.remove(id)) _expanded.add(id);
                        }),
                        onAddSet: () => widget.onOpenForm(exercise, item, null),
                        onEditSet: (set) =>
                            widget.onOpenForm(exercise, item, set),
                        onDeleteSet: widget.onDelete,
                      );
                    },
                  );
            });
      },
    );
  }
}
