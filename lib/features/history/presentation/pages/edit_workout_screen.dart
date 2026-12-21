import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../../exercises/presentation/pages/select_exercise_screen.dart';
import '../../../sets/domain/entities/set_entity.dart';
import '../../../sets/presentation/pages/set_form_screen.dart';
import '../../../workout/domain/entities/workout_entity.dart';
import '../../../workout/domain/entities/workout_exercise_entity.dart';
import '../../../workout/presentation/pages/workout_session_screen.dart';
import '../../domain/entities/workout_details.dart';
import '../../domain/usecases/history_exception.dart';
import '../providers/workout_edit_controller.dart';

class EditWorkoutScreen extends ConsumerStatefulWidget {
  const EditWorkoutScreen({super.key, required this.original});
  final WorkoutEntity original;

  @override
  ConsumerState<EditWorkoutScreen> createState() {
    return _EditWorkoutScreenState();
  }
}

class _EditWorkoutScreenState extends ConsumerState<EditWorkoutScreen> {
  bool _saving = false;

  WorkoutEditController get _controller =>
      ref.read(workoutEditProvider(widget.original).notifier);

  Future<bool> _form(ExerciseEntity exercise,
      {WorkoutExerciseEntity? entry, int? setIndex}) async {
    final previous = setIndex == null ? null : entry!.loadedSets[setIndex];
    final data = await Navigator.push<SetFormData>(
        context,
        MaterialPageRoute(
          builder: (_) => SetFormScreen(
              exercise: exercise,
              sets: entry?.sets ?? const [],
              initialSet: previous),
        ));
    if (!mounted || data == null) return false;
    final next = SetEntity(
        setId: previous?.setId,
        workoutExerciseId: entry?.workoutExerciseId,
        weight: data.weight,
        reps: data.reps,
        restTime: data.restTime,
        notes: data.notes);
    if (entry == null) {
      _controller.addExercise(exercise, next);
    } else {
      _controller.changeSet(entry, setIndex, next);
    }
    return true;
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await _controller.save();
      if (mounted) Navigator.pop(context);
    } catch (error, stack) {
      developer.log('Ошибка сохранения истории',
          error: error, stackTrace: stack);
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(error is HistoryException
              ? error.message
              : 'Не удалось сохранить тренировку. Проверьте подходы и повторите.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final workout = ref.watch(workoutEditProvider(widget.original));
    final entries = workout.entries;
    return PopScope(
        canPop: !_saving,
        child: AbsorbPointer(
            absorbing: _saving,
            child: Stack(children: [
              WorkoutSessionScreen(
                title: DateFormat('d MMMM yyyy', 'ru_RU')
                    .format(workout.createdAt.toLocal()),
                emptyMessage:
                    'Все упражнения удалены. Галочка удалит тренировку из истории. Вернитесь назад, чтобы отменить изменения.',
                actionTooltip: entries.isEmpty
                    ? 'Удалить тренировку'
                    : 'Сохранить изменения',
                onConfirm: _save,
                onAddExercise: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                        builder: (_) => SelectExerciseScreen(onSelect: _form))),
                items: entries,
                keyFor: _controller.keyFor,
                onOpenForm: (exercise, i, j) =>
                    _form(exercise, entry: entries[i], setIndex: j),
                onDelete: (i, j) => _controller.changeSet(entries[i], j, null),
              ),
              if (_saving) const Center(child: CircularProgressIndicator()),
            ])));
  }
}
