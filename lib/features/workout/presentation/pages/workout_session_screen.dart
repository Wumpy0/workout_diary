import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_page_bar.dart';
import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../../exercises/presentation/providers/exercise_presentation_providers.dart';
import '../../domain/entities/workout_exercise_entity.dart';
import '../widgets/expandable_exercise_widget.dart';
import '../widgets/workout_scaffold.dart';

class WorkoutSessionScreen extends StatefulWidget {
  const WorkoutSessionScreen(
      {super.key,
      required this.title,
      required this.actionTooltip,
      this.emptyMessage = 'Нет упражнений. Нажмите «+», чтобы добавить.',
      required this.onConfirm,
      required this.onAddExercise,
      required this.items,
      this.keyFor,
      this.showBackButton = true,
      required this.onOpenForm,
      required this.onDelete});
  final String title;
  final String actionTooltip;
  final String emptyMessage;
  final VoidCallback onConfirm;
  final VoidCallback onAddExercise;
  final bool showBackButton;
  final List<WorkoutExerciseEntity> items;
  final Object Function(WorkoutExerciseEntity)? keyFor;
  final void Function(ExerciseEntity, int, int?) onOpenForm;
  final void Function(int, int) onDelete;

  @override
  State<WorkoutSessionScreen> createState() {
    return _WorkoutSessionScreenState();
  }
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  final _expanded = <Object>{};

  @override
  Widget build(BuildContext context) {
    return WorkoutScaffold(
      appBar: AppPageBar(
        title: widget.title,
        showBackButton: widget.showBackButton,
        action: (
          icon: Icons.check,
          tooltip: widget.actionTooltip,
          onPressed: widget.onConfirm
        ),
      ),
      buttonIcon: Icons.add,
      buttonTooltip: 'Добавить упражнение',
      onPressed: widget.onAddExercise,
      body: widget.items.isEmpty
          ? Center(
              child: Text(widget.emptyMessage, textAlign: TextAlign.center))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: widget.items.length,
              itemBuilder: (context, index) {
                final item = widget.items[index];
                final id =
                    widget.keyFor?.call(item) ?? item.workoutExerciseId ?? item;
                Widget buildItem(ExerciseEntity exercise) {
                  return ExpandableExerciseWidget(
                    key: ValueKey(id),
                    exercise: exercise,
                    sets: item.sets ?? const [],
                    expanded: _expanded.contains(id),
                    onToggle: () => setState(() {
                      if (!_expanded.remove(id)) _expanded.add(id);
                    }),
                    onAddSet: () => widget.onOpenForm(exercise, index, null),
                    onEditSet: (set) => widget.onOpenForm(exercise, index, set),
                    onDeleteSet: (set) => widget.onDelete(index, set),
                  );
                }

                if (item.exercise case final exercise?) {
                  return buildItem(exercise);
                }
                final provider = getExerciseByIdProvider(item.exerciseId);
                return Consumer(
                    key: ValueKey(id),
                    builder: (context, ref, child) {
                      return ref.watch(provider).when(
                            loading: () => const SizedBox(
                                height: 75,
                                child:
                                    Center(child: CircularProgressIndicator())),
                            error: (_, stack) => TextButton(
                                onPressed: () => ref.invalidate(provider),
                                child: const Text(
                                    'Не удалось загрузить упражнение. Повторить')),
                            data: (exercise) {
                              if (exercise == null) {
                                return const Text('Упражнение не найдено');
                              }
                              return buildItem(exercise);
                            },
                          );
                    });
              },
            ),
    );
  }
}
