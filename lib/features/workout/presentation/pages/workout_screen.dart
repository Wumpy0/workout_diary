import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../../exercises/presentation/pages/select_exercise_screen.dart';
import '../../../history/presentation/providers/history_providers.dart';
import '../../../sets/domain/entities/set_entity.dart';
import '../../../sets/domain/providers/set_domain_providers.dart';
import '../../../sets/presentation/pages/set_form_screen.dart';
import '../../domain/entities/workout_entity.dart';
import '../../domain/entities/workout_exercise_entity.dart';
import '../../domain/providers/workout_domain_providers.dart';
import '../providers/workout_presentation_providers.dart';
import 'workout_exercises_screen.dart';
import 'workout_session_screen.dart';

class WorkoutScreen extends ConsumerWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentWorkoutAsync = ref.watch(currentWorkoutWithDetailsProvider);

    return currentWorkoutAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Scaffold(
        body: Center(
          child: TextButton(
              onPressed: () =>
                  ref.invalidate(currentWorkoutWithDetailsProvider),
              child: const Text('Не удалось загрузить тренировку. Повторить')),
        ),
      ),
      data: (currentWorkout) {
        return _WorkoutContent(
          currentWorkout: currentWorkout,
        );
      },
    );
  }
}

class _WorkoutContent extends ConsumerStatefulWidget {
  final WorkoutEntity? currentWorkout;

  const _WorkoutContent({required this.currentWorkout});

  @override
  ConsumerState<_WorkoutContent> createState() => _WorkoutContentState();
}

class _WorkoutContentState extends ConsumerState<_WorkoutContent> {
  static const _days = [
    'Понедельник',
    'Вторник',
    'Среда',
    'Четверг',
    'Пятница',
    'Суббота',
    'Воскресенье'
  ];

  bool _busy = false;

  Future<void> _openCatalog([String query = '']) async {
    await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => SelectExerciseScreen(
              initialQuery: query.trim(), onSelect: _openSetForm),
        ));
  }

  Future<void> _deleteSet(SetEntity set) async {
    if (_busy) return;
    _busy = true;
    try {
      await ref.read(deleteSetUseCaseProvider)(set.setId);
      if (mounted) ref.invalidate(currentWorkoutWithDetailsProvider);
    } catch (error) {
      if (mounted) _showErrorSnackBar('Не удалось удалить подход');
    } finally {
      _busy = false;
    }
  }

  Future<bool> _openSetForm(ExerciseEntity exercise,
      {WorkoutExerciseEntity? item, SetEntity? initialSet}) async {
    if (_busy) return false;
    final result = await Navigator.push<SetFormData>(
      context,
      MaterialPageRoute(
          builder: (_) => SetFormScreen(
                exercise: exercise,
                sets: item?.sets ?? const [],
                initialSet: initialSet,
                onSave: (data) async {
                  if (initialSet != null) {
                    await ref.read(updateSetUseCaseProvider)(
                      set: initialSet,
                      weight: data.weight,
                      reps: data.reps,
                      restTime: data.restTime,
                      notes: data.notes,
                    );
                  } else if (item != null) {
                    await ref.read(addSetUseCaseProvider)(
                      workoutExerciseId: item.workoutExerciseId,
                      weight: data.weight,
                      reps: data.reps,
                      restTime: data.restTime,
                      notes: data.notes,
                    );
                  } else {
                    await ref.read(addExerciseWithFirstSetUseCaseProvider)(
                      workoutId: widget.currentWorkout?.workoutId,
                      exerciseId: exercise.exerciseId,
                      weight: data.weight,
                      reps: data.reps,
                      restTime: data.restTime,
                      notes: data.notes,
                    );
                  }
                },
              )),
    );
    if (result != null && mounted) {
      ref.invalidate(currentWorkoutWithDetailsProvider);
    }
    return result != null;
  }

  Future<void> _completeWorkout() async {
    if (widget.currentWorkout == null) {
      _showErrorSnackBar('Нет активной тренировки');
      return;
    }

    if (_busy) return;
    _busy = true;
    try {
      final completeWorkoutUseCase = ref.read(completeWorkoutUseCaseProvider);
      await completeWorkoutUseCase(widget.currentWorkout!.workoutId);

      if (mounted) {
        ref.invalidate(currentWorkoutWithDetailsProvider);
        // Инвалидируем кэш истории, чтобы новая завершённая тренировка отобразилась
        ref.invalidate(workoutsByMonthProvider);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Тренировка завершена и сохранена!'),
            backgroundColor: context.themeColors.successColor,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) _showErrorSnackBar('Ошибка при сохранении тренировки');
    } finally {
      _busy = false;
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: context.themeColors.errorColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final workout = widget.currentWorkout;
    if (workout == null) {
      return WorkoutExercisesScreen(
          onSearch: _openCatalog, onSelect: _openSetForm);
    }
    return WorkoutSessionScreen(
      key: ValueKey(workout.workoutId),
      title: _days[workout.createdAt.toLocal().weekday - 1],
      showBackButton: false,
      actionTooltip: 'Завершить тренировку',
      onConfirm: _completeWorkout,
      onAddExercise: _openCatalog,
      items: workout.workoutExercises ?? const [],
      onDelete: _deleteSet,
      onOpenForm: (exercise, item, set) =>
          _openSetForm(exercise, item: item, initialSet: set),
    );
  }
}
