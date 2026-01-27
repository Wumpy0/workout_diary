import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show Value;
import '../database/app_database.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../widgets/expandable_exercise_widget.dart';
import '../widgets/dialogs.dart';
import 'select_exercise_screen.dart';

class AddWorkoutScreen extends StatefulWidget {
  final AppDatabase database;
  final int userId;

  const AddWorkoutScreen({
    super.key,
    required this.database,
    required this.userId,
  });

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  int? _currentWorkoutId;
  List<WorkoutExerciseWithSets> _workoutExercises = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeWorkout();
  }

  Future<void> _initializeWorkout() async {
    try {
      // Пытаемся загрузить текущую (незавершённую) тренировку
      final currentWorkout = await widget.database.getCurrentWorkout(widget.userId);
      
      if (currentWorkout != null) {
        // Есть активная тренировка, загружаем её и её упражнения
        setState(() => _currentWorkoutId = currentWorkout.workoutId);
        
        // Загружаем упражнения для тренировки
        await _refreshWorkoutExercises();
      }
      
      if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      _showErrorSnackBar('Ошибка при инициализации тренировки');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addExerciseToWorkout(ExerciseData exercise) async {
    // Если нет активной тренировки, создаём её перед добавлением упражнения
    if (_currentWorkoutId == null) {
      try {
        final workoutId = await widget.database.createWorkout(
          userId: widget.userId,
          date: DateTime.now(),
          duration: 0,
        );
        setState(() => _currentWorkoutId = workoutId);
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
        // Добавляем упражнение в тренировку
        final workoutExerciseId =
            await widget.database.addExerciseToWorkout(
          workoutId: _currentWorkoutId!,
          exerciseId: exercise.exerciseId,
        );

        // Добавляем первый подход
        await widget.database.addSet(
          workoutExerciseId: workoutExerciseId,
          weight: setData['weight'] as double,
          reps: setData['reps'] as int,
          restTime: setData['restTime'] as int,
          notes: setData['notes'] as String,
        );

        await _refreshWorkoutExercises();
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
            .firstWhere((e) => e.workoutExercise.workoutExerciseId ==
                workoutExerciseId)
            .exercise,
      ),
    );

    if (setData != null && mounted) {
      try {
        await widget.database.addSet(
          workoutExerciseId: workoutExerciseId,
          weight: setData['weight'] as double,
          reps: setData['reps'] as int,
          restTime: setData['restTime'] as int,
          notes: setData['notes'] as String,
        );
        await _refreshWorkoutExercises();
      } catch (e) {
        _showErrorSnackBar('Ошибка при добавлении подхода');
      }
    }
  }

  Future<void> _completeWorkout() async {
    if (_currentWorkoutId == null) {
      _showErrorSnackBar('Нет активной тренировки');
      return;
    }

    try {
      final workout = await widget.database.getWorkoutById(_currentWorkoutId!);
      if (workout != null) {
        final duration = DateTime.now().difference(workout.date).inMinutes;
        final updatedWorkout = workout.copyWith(
          duration: duration,
          completedAt: Value(DateTime.now()),
        );
        await widget.database.updateWorkout(updatedWorkout);

        if (mounted) {
          setState(() {
            _currentWorkoutId = null;
            _workoutExercises = [];
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Тренировка завершена и сохранена!'),
              backgroundColor: AppColors.successGreen,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      _showErrorSnackBar('Ошибка при сохранении тренировки');
    }
  }

  Future<void> _refreshWorkoutExercises() async {
    if (_currentWorkoutId == null) return;

    try {
      final exercises =
          await widget.database.getExercisesInWorkout(_currentWorkoutId!);
      List<WorkoutExerciseWithSets> result = [];

      for (final we in exercises) {
        final exercise =
            await widget.database.getExerciseById(we.exerciseId);
        final sets = await widget.database.getSetsForExercise(
          we.workoutExerciseId,
        );

        if (exercise != null) {
          result.add(
            WorkoutExerciseWithSets(
              workoutExercise: we,
              exercise: exercise,
              sets: sets,
            ),
          );
        }
      }

      if (mounted) {
        setState(() => _workoutExercises = result);
      }
    } catch (e) {
      _showErrorSnackBar('Ошибка при загрузке упражнений');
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
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Список упражнений
            Expanded(
              child: _currentWorkoutId == null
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
                color: AppColors.primaryIndigo.withOpacity(AppConstants.opacityMedium),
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
            onPressed: _currentWorkoutId != null ? _completeWorkout : null,
            backgroundColor: AppColors.dangerRed,
            elevation: AppConstants.elevationLarge,
            child: const Icon(Icons.check, color: Colors.white),
          ),
          const SizedBox(width: AppConstants.paddingMedium),
          // Кнопка добавления упражнения
          Expanded(
            child: ElevatedButton(
              onPressed: () async {
                final result = await showDialog<ExerciseData>(
                  context: context,
                  builder: (context) => Dialog(
                    insetPadding: const EdgeInsets.all(0),
                    shape: const RoundedRectangleBorder(),
                    child: SelectExerciseScreen(
                      database: widget.database,
                    ),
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
  final WorkoutExerciseData workoutExercise;
  final ExerciseData exercise;
  final List<SetData> sets;

  WorkoutExerciseWithSets({
    required this.workoutExercise,
    required this.exercise,
    required this.sets,
  });
}