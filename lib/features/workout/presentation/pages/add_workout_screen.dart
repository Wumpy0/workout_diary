import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../../exercises/presentation/pages/select_exercise_screen.dart';
import '../../../exercises/presentation/providers/exercise_presentation_providers.dart';
import '../../../history/presentation/providers/history_providers.dart';
import '../../../sets/domain/entities/set_entity.dart';
import '../../../sets/domain/providers/set_domain_providers.dart';
import '../../../sets/presentation/pages/set_form_screen.dart';
import '../../domain/entities/workout_entity.dart';
import '../../domain/entities/workout_exercise_entity.dart';
import '../../domain/providers/workout_domain_providers.dart';
import '../providers/workout_presentation_providers.dart';
import '../widgets/expandable_exercise_widget.dart';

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
  List<WorkoutExerciseEntity> get _workoutExercises =>
      widget.currentWorkout?.workoutExercises ?? const [];

  Future<void> _openSetForm(ExerciseEntity exercise,
      {WorkoutExerciseEntity? item, SetEntity? initialSet}) async {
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
  }

  Future<void> _completeWorkout() async {
    if (widget.currentWorkout == null) {
      _showErrorSnackBar('Нет активной тренировки');
      return;
    }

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
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: widget.currentWorkout == null
                  ? _buildEmptyState()
                  : _buildWorkoutContent(),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingXLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.paddingXLarge),
              decoration: BoxDecoration(
                color: context.themeColors.accentColor
                    .withValues(alpha: AppConstants.opacityMedium),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add_circle_outline,
                size: AppConstants.iconSizeXXXLarge,
                color: context.themeColors.accentColor,
              ),
            ),
            const SizedBox(height: AppConstants.paddingXXLarge),
            Text(
              'Начните новую тренировку',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppConstants.paddingXLarge),
            Text(
              'Нажмите "Добавить упражнение" внизу,\nчтобы начать',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: context.themeColors.tertiaryTextColor,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutContent() {
    return ListView.builder(
      padding: const EdgeInsets.only(
        top: AppConstants.paddingLarge,
        bottom: AppConstants.paddingLarge,
      ),
      itemCount: _workoutExercises.length,
      itemBuilder: (context, index) {
        final item = _workoutExercises[index];
        final exerciseAsync =
            ref.watch(getExerciseByIdProvider(item.exerciseId));

        return exerciseAsync.when(
          data: (exercise) {
            if (exercise == null) {
              return const SizedBox.shrink();
            }

            return ExpandableExerciseWidget(
              exercise: exercise,
              sets: item.sets ?? const [],
              onAddSet: () => _openSetForm(exercise, item: item),
              onEditSet: (set) =>
                  _openSetForm(exercise, item: item, initialSet: set),
              onRemoveExercise: () {},
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.all(AppConstants.paddingLarge),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, stackTrace) => Padding(
            padding: const EdgeInsets.all(AppConstants.paddingLarge),
            child: Text('Ошибка загрузки упражнения: $error'),
          ),
        );
      },
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingLarge),
      decoration: BoxDecoration(
        color: context.themeColors.surfaceColor,
        border: Border(
          top: BorderSide(
            color: context.themeColors.borderColor,
          ),
        ),
      ),
      child: Row(
        children: [
          FloatingActionButton(
            onPressed: widget.currentWorkout != null ? _completeWorkout : null,
            backgroundColor: context.themeColors.errorColor,
            elevation: AppConstants.elevationLarge,
            child: const Icon(Icons.check),
          ),
          const SizedBox(width: AppConstants.paddingMedium),
          Expanded(
            child: ElevatedButton(
              onPressed: () async {
                final result = await showDialog<ExerciseEntity>(
                  context: context,
                  builder: (context) => const Dialog(
                    insetPadding: EdgeInsets.all(0),
                    shape: RoundedRectangleBorder(),
                    child: SelectExerciseScreen(),
                  ),
                );

                if (result != null && mounted) {
                  await _openSetForm(result);
                }
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    vertical: AppConstants.padding10),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppConstants.borderRadiusSmall),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add),
                  const SizedBox(width: AppConstants.paddingSmall),
                  const Text(
                    'Добавить упражнение',
                    style: TextStyle(fontSize: AppConstants.fontSizeMedium),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
