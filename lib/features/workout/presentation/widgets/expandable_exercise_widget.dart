import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../../sets/domain/entities/set_entity.dart';
import '../../../sets/presentation/format_set_number.dart';

/// Развёртываемый виджет упражнения с подходами
class ExpandableExerciseWidget extends StatefulWidget {
  final ExerciseEntity exercise;
  final List<SetEntity> sets;
  final ValueChanged<SetEntity> onEditSet;
  final VoidCallback onAddSet;
  final VoidCallback onRemoveExercise;

  const ExpandableExerciseWidget({
    super.key,
    required this.exercise,
    required this.sets,
    required this.onAddSet,
    required this.onEditSet,
    required this.onRemoveExercise,
  });

  @override
  State<ExpandableExerciseWidget> createState() =>
      _ExpandableExerciseWidgetState();
}

class _ExpandableExerciseWidgetState extends State<ExpandableExerciseWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppConstants.durationNormal,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpansion() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;

    return Container(
      margin: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingLarge,
          vertical: AppConstants.paddingSmall),
      decoration: BoxDecoration(
        color: colors.contrastBackgroundColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(color: colors.contrastBorderColor),
      ),
      child: Column(
        children: [
          // Header with exercise name
          InkWell(
            onTap: _toggleExpansion,
            borderRadius:
                BorderRadius.circular(AppConstants.borderRadiusMedium),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingLarge),
              child: Row(
                children: [
                  // Exercise icon
                  Container(
                    padding: const EdgeInsets.all(AppConstants.paddingSmall),
                    decoration: BoxDecoration(
                      color: context.themeColors.accentColor
                          .withValues(alpha: AppConstants.opacitySmall),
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
                  // Exercise info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.exercise.name,
                          style: TextStyle(
                            color: colors.textPrimaryColor,
                            fontSize: AppConstants.fontSizeBase,
                            fontWeight: AppConstants.fontWeightSemiBold,
                          ),
                        ),
                        const SizedBox(height: AppConstants.padding6),
                        Text(
                          '${widget.exercise.muscleGroup} • ${widget.sets.length} подходов',
                          style: TextStyle(
                            color: context.themeColors.mutedTextColor,
                            fontSize: AppConstants.fontSize13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Expand icon with animation
                  RotationTransition(
                    turns: Tween<double>(begin: 0, end: 0.5)
                        .animate(_animationController),
                    child: Icon(
                      Icons.expand_more,
                      color: context.themeColors.tertiaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Expanded content
          if (_isExpanded) ...[
            Container(
              height: AppConstants.dividerHeight,
              color: colors.contrastBorderColor,
            ),
            Padding(
              padding: const EdgeInsets.all(AppConstants.paddingLarge),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sets list
                  if (widget.sets.isNotEmpty) ...[
                    Text(
                      'Подходы',
                      style: TextStyle(
                        color: colors.textPrimaryColor,
                        fontSize: AppConstants.fontSizeMedium,
                        fontWeight: AppConstants.fontWeightMedium,
                      ),
                    ),
                    const SizedBox(height: AppConstants.paddingMedium),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: widget.sets.length,
                      itemBuilder: (context, index) {
                        final set = widget.sets[index];
                        return Padding(
                          padding: const EdgeInsets.only(
                              bottom: AppConstants.paddingSmall),
                          child: InkWell(
                              onTap: () => widget.onEditSet(set),
                              child: _SetRow(set: set, index: index + 1)),
                        );
                      },
                    ),
                    const SizedBox(height: AppConstants.paddingMedium),
                  ] else ...[
                    Text(
                      'Нет подходов',
                      style: TextStyle(
                        color: context.themeColors.tertiaryTextColor,
                        fontSize: AppConstants.fontSizeMedium,
                      ),
                    ),
                    const SizedBox(height: AppConstants.paddingMedium),
                  ],
                  // Add set button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: widget.onAddSet,
                      icon: const Icon(Icons.add,
                          size: AppConstants.iconSizeSmall),
                      label: const Text('Добавить подход'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.themeColors.accentColor
                            .withValues(alpha: AppConstants.opacityLight),
                        foregroundColor: context.themeColors.accentColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              AppConstants.borderRadiusSmall),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Widget для отображения строки подхода
class _SetRow extends StatelessWidget {
  final SetEntity set;
  final int index;

  const _SetRow({
    required this.set,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;

    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color:
            colors.overlayColor.withValues(alpha: AppConstants.opacityDisabled),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Подход $index',
            style: TextStyle(
              color: colors.textPrimaryColor,
              fontSize: AppConstants.fontSize13,
              fontWeight: AppConstants.fontWeightMedium,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingLarge),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _SetInfo(
                    label: 'Вес',
                    value: '${formatSetNumber(set.weight)} кг',
                  ),
                  _SetInfo(
                    label: 'Повторения',
                    value: '${set.reps}',
                  ),
                  _SetInfo(
                    label: 'Отдых',
                    value: '${set.restTime}с',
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

/// Widget для информации о подходе
class _SetInfo extends StatelessWidget {
  final String label;
  final String value;

  const _SetInfo({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            color: context.themeColors.tertiaryTextColor,
            fontSize: AppConstants.fontSize11,
          ),
        ),
        const SizedBox(height: AppConstants.padding2),
        Text(
          value,
          style: TextStyle(
            color: context.themeColors.accentColor,
            fontSize: AppConstants.fontSizeSmall,
            fontWeight: AppConstants.fontWeightSemiBold,
          ),
        ),
      ],
    );
  }
}
