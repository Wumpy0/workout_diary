import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/workout_entity.dart';
import '../../domain/entities/workout_exercise_entity.dart';
import '../../domain/providers/workout_domain_providers.dart';
import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../../exercises/domain/providers/exercise_domain_providers.dart';
import '../../../exercises/presentation/providers/exercise_presentation_providers.dart';
import '../providers/workout_presentation_providers.dart';
import '../../../profile/domain/providers/profile_domain_providers.dart';
import '../../../../core/providers/database_providers.dart';
import '../widgets/dialogs.dart';
import '../widgets/expandable_exercise_widget.dart';
import '../../../exercises/presentation/pages/select_exercise_screen.dart';
import '../../../history/presentation/providers/history_providers.dart';
// WorkoutWithDetails moved into `WorkoutEntity.workoutExercises`

class AddWorkoutScreen extends ConsumerWidget {
  const AddWorkoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentWorkoutAsync = ref.watch(currentWorkoutProvider);

    return currentWorkoutAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Scaffold(
        body: Center(
          child: Text('Ошибка: $err'),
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
  List<WorkoutExerciseEntity> _workoutExercises = [];

  @override
  void initState() {
    super.initState();
    if (widget.currentWorkout != null) {
      _loadWorkoutExercises();
    }
  }

  Future<void> _loadWorkoutExercises() async {
    if (widget.currentWorkout == null) return;

    try {
      final getWorkoutWithDetailsUseCase = ref.read(getWorkoutWithDetailsUseCaseProvider);
      final workout = await getWorkoutWithDetailsUseCase(
        widget.currentWorkout!.workoutId,
      );

      if (workout == null) {
        _showErrorSnackBar('Тренировка не найдена');
        return;
      }

      if (mounted) {
        setState(() => _workoutExercises = workout.workoutExercises ?? []);
      }
    } catch (e) {
      _showErrorSnackBar('Ошибка при загрузке упражнений');
    }
  }

  Future<void> _addExerciseToWorkout(ExerciseEntity exercise) async {
    int workoutId = widget.currentWorkout?.workoutId ?? 0;

    if (workoutId == 0) {
      try {
        final db = ref.read(databaseProvider);
        final userId = ref.read(userIdProvider).requireValue;
        workoutId = await db.createWorkout(
          userId: userId,
        );
        ref.invalidate(currentWorkoutProvider);
      } catch (e) {
        _showErrorSnackBar('Ошибка при создании тренировки');
        return;
      }
    }

    final setData = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AddExerciseToWorkoutDialog(exercise: exercise),
    );

    if (setData != null && mounted) {
      try {
        final db = ref.read(databaseProvider);

        final workoutExerciseId = await db.addExerciseToWorkout(
          workoutId: workoutId,
          exerciseId: exercise.exerciseId,
        );

        await db.addSet(
          workoutExerciseId: workoutExerciseId,
          weight: setData['weight'] as double,
          reps: setData['reps'] as int,
          restTime: setData['restTime'] as int,
          notes: setData['notes'] as String,
        );

        await _loadWorkoutExercises();
      } catch (e) {
        _showErrorSnackBar('Ошибка при добавлении упражнения');
      }
    }
  }

  Future<void> _addSetToExercise(int workoutExerciseId) async {
    late final WorkoutExerciseEntity workoutExercise;

    try {
      workoutExercise = _workoutExercises.firstWhere(
        (e) => e.workoutExerciseId == workoutExerciseId,
      );
    } catch (_) {
      _showErrorSnackBar('Упражнение не найдено');
      return;
    }

    try {
      final getExerciseByIdUseCase = ref.read(getExerciseByIdUseCaseProvider);
      final exercise = await getExerciseByIdUseCase(
        workoutExercise.exerciseId,
      );

      if (exercise == null) {
        _showErrorSnackBar('Упражнение не найдено');
        return;
      }

      final setData = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (context) => AddSetDialog(exercise: exercise),
      );

      if (setData != null && mounted) {
        try {
          final db = ref.read(databaseProvider);
          await db.addSet(
            workoutExerciseId: workoutExerciseId,
            weight: setData['weight'] as double,
            reps: setData['reps'] as int,
            restTime: setData['restTime'] as int,
            notes: setData['notes'] as String,
          );
          await _loadWorkoutExercises();
        } catch (e) {
          _showErrorSnackBar('Ошибка при добавлении подхода');
        }
      }
    } catch (e) {
      _showErrorSnackBar('Ошибка при загрузке упражнения');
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
        setState(() => _workoutExercises = []);
        ref.invalidate(currentWorkoutProvider);
        // Инвалидируем кэш истории, чтобы новая завершённая тренировка отобразилась
        ref.invalidate(workoutsByMonthProvider);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Тренировка завершена и сохранена!'),
            backgroundColor: AppColors.successGreen,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      _showErrorSnackBar('Ошибка при сохранении тренировки');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.dangerRed,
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
                color: AppColors.primaryIndigo
                    .withOpacity(AppConstants.opacityMedium),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_circle_outline,
                size: AppConstants.iconSizeXXXLarge,
                color: AppColors.primaryIndigo,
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
                    color: AppColors.tertiaryText,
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
              onAddSet: () => _addSetToExercise(
                item.workoutExerciseId,
              ),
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
            backgroundColor: AppColors.dangerRed,
            elevation: AppConstants.elevationLarge,
            child: const Icon(Icons.check, color: Colors.white),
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
                  await _addExerciseToWorkout(result);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryIndigo,
                padding: const EdgeInsets.symmetric(
                    vertical: AppConstants.padding10),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppConstants.borderRadiusSmall),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, color: Colors.white),
                  SizedBox(width: AppConstants.paddingSmall),
                  Text(
                    'Добавить упражнение',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: AppConstants.fontSizeMedium),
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
