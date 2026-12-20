import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_page_bar.dart';
import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../../exercises/presentation/providers/exercise_presentation_providers.dart';
import '../../../sets/domain/entities/set_entity.dart';
import '../../domain/entities/workout_exercise_entity.dart';
import '../widgets/expandable_exercise_widget.dart';
import '../widgets/workout_scaffold.dart';

class WorkoutSessionScreen extends StatefulWidget {
  const WorkoutSessionScreen(
      {super.key,
      required this.title,
      required this.actionTooltip,
      required this.onConfirm,
      required this.onAddExercise,
      required this.items,
      this.showBackButton = true,
      required this.onOpenForm,
      required this.onDelete});
  final String title;
  final String actionTooltip;
  final VoidCallback onConfirm;
  final VoidCallback onAddExercise;
  final bool showBackButton;
  final List<WorkoutExerciseEntity> items;
  final void Function(ExerciseEntity, WorkoutExerciseEntity, SetEntity?)
      onOpenForm;
  final ValueChanged<SetEntity> onDelete;

  @override
  State<WorkoutSessionScreen> createState() {
    return _WorkoutSessionScreenState();
  }
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  final _expanded = <int>{};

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
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: 96),
        itemCount: widget.items.length,
        itemBuilder: (context, index) {
          final item = widget.items[index];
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
                          onAddSet: () =>
                              widget.onOpenForm(exercise, item, null),
                          onEditSet: (set) =>
                              widget.onOpenForm(exercise, item, set),
                          onDeleteSet: widget.onDelete,
                        );
                      },
                    );
              });
        },
      ),
    );
  }
}
