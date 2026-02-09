import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../workout/data/models/workout_model.dart';
import '../providers/history_providers.dart';

class WorkoutHistoryCard extends ConsumerStatefulWidget {
  final dynamic workout;

  const WorkoutHistoryCard({
    super.key,
    required this.workout,
  });

  @override
  ConsumerState<WorkoutHistoryCard> createState() => _WorkoutHistoryCardState();
}

class _WorkoutHistoryCardState extends ConsumerState<WorkoutHistoryCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final workout = widget.workout as WorkoutModel;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor =
        isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);
    final borderColor =
        isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textColor =
        isDarkMode ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B);

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: () {
              setState(() => _isExpanded = !_isExpanded);
            },
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              child: Row(
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryIndigo.withOpacity(0.15),
                      borderRadius:
                          BorderRadius.circular(AppConstants.borderRadiusSmall),
                    ),
                    child: const Icon(
                      Icons.fitness_center,
                      color: AppColors.primaryIndigo,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingMedium),
                  // Workout info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          workout.notes.isNotEmpty ? workout.notes : 'Тренировка',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            _buildWorkoutVolume(workout),
                            const SizedBox(width: 12),
                            _buildIntensityBadge(workout.intensityAvg),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Expand icon
                  Icon(
                    _isExpanded 
                      ? Icons.expand_less 
                      : Icons.expand_more,
                    color: AppColors.primaryIndigo,
                  ),
                ],
              ),
            ),
          ),
          // Expandable content
          if (_isExpanded)
            Column(
              children: [
                Container(
                  height: 1,
                  color: borderColor,
                ),
                Padding(
                  padding: const EdgeInsets.all(AppConstants.paddingMedium),
                  child: _buildExercisesList(context, workout),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildWorkoutVolume(WorkoutModel workout) {
    // Теперь просто читаем volume из БД (заполняется триггерами)
    return Text(
      '${workout.volume.toStringAsFixed(0)} кг',
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Colors.grey[600],
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildIntensityBadge(double intensity) {
    final label = _getIntensityLabel(intensity);
    final color = _getIntensityColor(intensity);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingSmall,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ).copyWith(
          color: color,
        ),
      ),
    );
  }

  Widget _buildExercisesList(BuildContext context, WorkoutModel workout) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final workoutRepo = ref.watch(historyWorkoutRepositoryProvider);

    return FutureBuilder(
      future: workoutRepo.getCompleteWorkout(workout.workoutId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(AppConstants.paddingMedium),
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            child: Text('Ошибка: ${snapshot.error}'),
          );
        }

        final completeWorkout = snapshot.data;
        if (completeWorkout == null || completeWorkout.exercises.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            child: Text(
              'Нет упражнений',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: completeWorkout.exercises.asMap().entries.map((entry) {
            final exercise = entry.value;

            return Padding(
              padding: EdgeInsets.only(
                bottom: entry.key < completeWorkout.exercises.length - 1
                    ? AppConstants.paddingMedium
                    : 0,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: isDarkMode
                      ? const Color(0xFF0F172A).withOpacity(0.8)
                      : const Color(0xFF1E293B).withOpacity(0.8),
                  borderRadius:
                      BorderRadius.circular(AppConstants.borderRadiusMedium),
                ),
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Exercise name on the left
                    Expanded(
                      flex: 1,
                      child: Text(
                        exercise.exercise.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppConstants.paddingLarge),
                    // Sets and Volume info on the right
                    Expanded(
                      flex: 1,
                      child: Row(
                        children: [
                          // Sets count
                          Expanded(
                            child: _buildExerciseInfo(
                              label: 'Подходы',
                              value: exercise.sets.length.toString(),
                            ),
                          ),
                          const SizedBox(width: AppConstants.paddingMedium),
                          // Volume (читаем из БД, заполняется триггерами)
                          Expanded(
                            child: _buildExerciseInfo(
                              label: 'Объём',
                              value: '${exercise.volume.toStringAsFixed(0)} кг',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildExerciseInfo({
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.primaryIndigo,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  String _getIntensityLabel(double intensity) {
    if (intensity >= 80) return 'Высокая';
    if (intensity >= 60) return 'Средняя';
    return 'Низкая';
  }

  Color _getIntensityColor(double intensity) {
    if (intensity >= 80) return AppColors.dangerRed;
    if (intensity >= 60) return AppColors.warningAmber;
    return AppColors.successGreen;
  }
}
