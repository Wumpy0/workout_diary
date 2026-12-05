import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../workout/domain/entities/workout_entity.dart';
import '../../../workout/domain/entities/workout_exercise_entity.dart';
import '../../../workout/domain/providers/workout_domain_providers.dart';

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
    final workout = widget.workout as WorkoutEntity;
    final colors = context.themeColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.contrastBackgroundColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(color: colors.contrastBorderColor),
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
                    padding: const EdgeInsets.all(AppConstants.paddingSmall),
                    decoration: BoxDecoration(
                      color: context.themeColors.accentColor.withOpacity(AppConstants.opacitySmall),
                      borderRadius:
                          BorderRadius.circular(AppConstants.borderRadiusSmall),
                    ),
                    child: Icon(
                      Icons.fitness_center,
                      color: context.themeColors.accentColor,
                      size: AppConstants.iconSize20,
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
                            fontWeight: AppConstants.fontWeightSemiBold,
                            color: colors.textPrimaryColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppConstants.padding6),
                        Row(
                          children: [
                            _buildWorkoutVolume(context, workout),
                            const SizedBox(width: AppConstants.padding10),
                            _buildIntensityBadge(context, workout.intensityAvg),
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
                    color: context.themeColors.accentColor,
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
                  height: AppConstants.dividerHeight,
                  color: colors.contrastBorderColor,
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

  Widget _buildWorkoutVolume(BuildContext context, WorkoutEntity workout) {
    // Теперь просто читаем volume из БД (заполняется триггерами)
    return Text(
      '${workout.volume.toStringAsFixed(0)} кг',
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: context.themeColors.metadataColor,
        fontWeight: AppConstants.fontWeightSemiBold,
      ),
    );
  }

  Widget _buildIntensityBadge(BuildContext context, double intensity) {
    final label = _getIntensityLabel(intensity);
    final color = _getIntensityColor(context, intensity);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingSmall,
        vertical: AppConstants.padding2,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(AppConstants.opacitySmall),
        borderRadius: BorderRadius.circular(AppConstants.borderRadius4),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: AppConstants.fontSize11,
          fontWeight: AppConstants.fontWeightSemiBold,
        ).copyWith(
          color: color,
        ),
      ),
    );
  }

  Widget _buildExercisesList(BuildContext context, WorkoutEntity workout) {
    final getWorkoutWithDetailsUseCase =
        ref.watch(getWorkoutWithDetailsUseCaseProvider);

    return FutureBuilder(
      future: getWorkoutWithDetailsUseCase(workout.workoutId),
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
        final workoutExercises = completeWorkout?.workoutExercises ?? const <WorkoutExerciseEntity>[];

        if (workoutExercises.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            child: Text(
              'Нет упражнений',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: context.themeColors.metadataColor,
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: workoutExercises.asMap().entries.map((entry) {
            final exercise = entry.value;
            final setsCount = exercise.sets?.length ?? 0;
            final exerciseName = 'Упражнение ${exercise.exerciseId}';

            return Padding(
              padding: EdgeInsets.only(
                bottom: entry.key < workoutExercises.length - 1
                    ? AppConstants.paddingMedium
                    : 0,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: context.themeColors.historyOverlayColor.withOpacity(0.8),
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
                        exerciseName,
                        style: TextStyle(
                          color: context.themeColors.onAccentColor,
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
                              context,
                              label: 'Подходы',
                              value: setsCount.toString(),
                            ),
                          ),
                          const SizedBox(width: AppConstants.paddingMedium),
                          // Volume (читаем из БД, заполняется триггерами)
                          Expanded(
                            child: _buildExerciseInfo(
                              context,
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

  Widget _buildExerciseInfo(BuildContext context, {
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            color: context.themeColors.tertiaryTextColor,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: context.themeColors.accentColor,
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

  Color _getIntensityColor(BuildContext context, double intensity) {
    if (intensity >= 80) return context.themeColors.errorColor;
    if (intensity >= 60) return context.themeColors.warningColor;
    return context.themeColors.successColor;
  }
}
