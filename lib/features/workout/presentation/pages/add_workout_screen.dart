import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_page_bar.dart';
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
import '../widgets/workout_exercises_view.dart';
import '../widgets/workout_session_view.dart';

class AddWorkoutScreen extends ConsumerWidget {
  const AddWorkoutScreen({super.key});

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
        return _AddWorkoutContent(
          currentWorkout: currentWorkout,
        );
      },
    );
  }
}

class _AddWorkoutContent extends ConsumerStatefulWidget {
  final WorkoutEntity? currentWorkout;

  const _AddWorkoutContent({required this.currentWorkout});

  @override
  ConsumerState<_AddWorkoutContent> createState() => _AddWorkoutContentState();
}

class _AddWorkoutContentState extends ConsumerState<_AddWorkoutContent> {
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
    final colors = context.themeColors;
    final workout = widget.currentWorkout;
    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppPageBar(
        showBackButton: false,
        title: workout == null
            ? 'Упражнения'
            : _days[workout.createdAt.toLocal().weekday - 1],
        action: workout == null
            ? null
            : (
                icon: Icons.check,
                tooltip: 'Завершить тренировку',
                onPressed: _completeWorkout,
              ),
      ),
      body: SafeArea(
        child: Center(
            child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingXLarge),
            child: workout == null
                ? WorkoutExercisesView(
                    onSearch: _openCatalog, onSelect: _openSetForm)
                : WorkoutSessionView(
                    workout: workout,
                    onDelete: _deleteSet,
                    onOpenForm: (exercise, item, set) =>
                        _openSetForm(exercise, item: item, initialSet: set),
                  ),
          ),
        )),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: IconButton(
        tooltip: workout == null ? 'Все упражнения' : 'Добавить упражнение',
        onPressed: () => _openCatalog(),
        style: IconButton.styleFrom(
          fixedSize: const Size.square(49),
          foregroundColor: colors.textPrimaryColor,
          backgroundColor: colors.surfaceColor,
          shape:
              CircleBorder(side: BorderSide(color: colors.contrastBorderColor)),
        ),
        icon: Icon(workout == null ? Icons.more_horiz : Icons.add),
      ),
    );
  }
}
