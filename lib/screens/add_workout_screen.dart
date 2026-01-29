import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_constants.dart';
import '../models/database/exercise_model.dart';
import '../models/database/set_model.dart';
import '../models/database/workout_exercise_model.dart';
import '../models/database/workout_model.dart';
import '../providers/providers.dart';
import '../theme/app_colors.dart';
import '../widgets/dialogs.dart';
import '../widgets/expandable_exercise_widget.dart';
import 'select_exercise_screen.dart';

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
  final WorkoutModel? currentWorkout;

  const _AddWorkoutContent({required this.currentWorkout});

  @override
  ConsumerState<_AddWorkoutContent> createState() =>
      _AddWorkoutContentState();
}

class _AddWorkoutContentState extends ConsumerState<_AddWorkoutContent> {
  List<WorkoutExerciseWithSets> _workoutExercises = [];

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
      final workoutRepo = ref.read(workoutRepositoryProvider);
      final completeWorkout = await workoutRepo.getCompleteWorkout(
        widget.currentWorkout!.workoutId,
      );

      if (completeWorkout == null) {
        _showErrorSnackBar('Тренировка не найдена');
        return;
      }

      List<WorkoutExerciseWithSets> result = [];

      for (final exercise in completeWorkout.exercises) {
        result.add(
          WorkoutExerciseWithSets(
            workoutExercise: WorkoutExerciseModel(
              workoutExerciseId: exercise.workoutExerciseId,
              workoutId: widget.currentWorkout!.workoutId,
              exerciseId: exercise.exercise.exerciseId,
              volume: exercise.volume,
              intensityAvg: exercise.intensityAvg,
              fatigueAvg: exercise.fatigueAvg,
              createdAt: DateTime.now(),
            ),
            exercise: exercise.exercise,
            sets: exercise.sets,
          ),
        );
      }

      if (mounted) {
        setState(() => _workoutExercises = result);
      }
    } catch (e) {
      _showErrorSnackBar('Ошибка при загрузке упражнений');
    }
  }

  Future<void> _addExerciseToWorkout(ExerciseModel exercise) async {
    int workoutId = widget.currentWorkout?.workoutId ?? 0;

    // Если нет активной тренировки, создаём её
    if (workoutId == 0) {
      try {
        final db = ref.read(databaseProvider);
        final userId = ref.read(userIdProvider);
        workoutId = await db.createWorkout(
          userId: userId,
          date: DateTime.now(),
          duration: 0,
        );
        // Инвалидируем провайдер текущей тренировки
        ref.invalidate(currentWorkoutProvider);
      } catch (e) {
        _showErrorSnackBar('Ошибка при создании тренировки');
        return;
      }
    }

    // Открываем диалог для заполнения первого подхода
    final setData = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AddExerciseToWorkoutDialog(exercise: exercise),
    );

    if (setData != null && mounted) {
      try {
        final db = ref.read(databaseProvider);

        // Добавляем упражнение в тренировку
        final workoutExerciseId = await db.addExerciseToWorkout(
          workoutId: workoutId,
          exerciseId: exercise.exerciseId,
        );

        // Добавляем первый подход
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
    final setData = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AddSetDialog(
        exercise: _workoutExercises
            .firstWhere((e) =>
                e.workoutExercise.workoutExerciseId == workoutExerciseId)
            .exercise,
      ),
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
  }

  Future<void> _completeWorkout() async {
    if (widget.currentWorkout == null) {
      _showErrorSnackBar('Нет активной тренировки');
      return;
    }

    try {
      final workoutUseCases = ref.read(workoutUseCasesProvider);
      
      // Используем бизнес-логику из Use Cases
      // Это включает расчет метрик, валидацию и другую логику
      await workoutUseCases.completeWorkout(widget.currentWorkout!.workoutId);

      if (mounted) {
        setState(() => _workoutExercises = []);
        // Инвалидируем провайдер текущей тренировки
        ref.invalidate(currentWorkoutProvider);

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
            // Список упражнений
            Expanded(
              child: widget.currentWorkout == null
                  ? _buildEmptyState()
                  : _buildWorkoutContent(),
            ),
            // Footer с кнопками
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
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
                    color: const Color(0xFF94A3B8),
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
        return ExpandableExerciseWidget(
          exercise: item.exercise,
          sets: item.sets,
          onAddSet: () => _addSetToExercise(
            item.workoutExercise.workoutExerciseId,
          ),
          onRemoveExercise: () {
            // TODO: Implement remove exercise
          },
        );
      },
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingLarge),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E293B)
            : Colors.white,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF334155)
                : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Row(
        children: [
          // Кнопка завершения тренировки
          FloatingActionButton(
            onPressed: widget.currentWorkout != null ? _completeWorkout : null,
            backgroundColor: AppColors.dangerRed,
            elevation: AppConstants.elevationLarge,
            child: const Icon(Icons.check, color: Colors.white),
          ),
          const SizedBox(width: AppConstants.paddingMedium),
          // Кнопка добавления упражнения
          Expanded(
            child: ElevatedButton(
              onPressed: () async {
                final result = await showDialog<ExerciseModel>(
                  context: context,
                  builder: (context) => Dialog(
                    insetPadding: const EdgeInsets.all(0),
                    shape: const RoundedRectangleBorder(),
                    child: const SelectExerciseScreen(),
                  ),
                );

                if (result != null && mounted) {
                  await _addExerciseToWorkout(result);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryIndigo,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'Добавить упражнение',
                    style: TextStyle(color: Colors.white, fontSize: 14),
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

class WorkoutExerciseWithSets {
  final WorkoutExerciseModel workoutExercise;
  final ExerciseModel exercise;
  final List<SetModel> sets;

  WorkoutExerciseWithSets({
    required this.workoutExercise,
    required this.exercise,
    required this.sets,
  });
}
