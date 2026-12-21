import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../workout/domain/entities/workout_entity.dart';
import '../../../workout/presentation/widgets/expandable_exercise_widget.dart';
import '../../domain/entities/workout_details.dart';

class HistoryWorkoutSection extends StatefulWidget {
  const HistoryWorkoutSection(
      {super.key,
      required this.workout,
      required this.index,
      required this.multiple,
      required this.onEdit});
  final WorkoutEntity workout;
  final int index;
  final bool multiple;
  final VoidCallback onEdit;

  @override
  State<HistoryWorkoutSection> createState() {
    return _HistoryWorkoutSectionState();
  }
}

class _HistoryWorkoutSectionState extends State<HistoryWorkoutSection> {
  late bool _open = widget.index == 0;
  final _expanded = <Object>{};

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final title =
        widget.multiple ? 'Тренировка ${widget.index + 1}' : 'Тренировка';
    return Padding(
        padding: const EdgeInsets.only(bottom: AppConstants.padding10),
        child: Column(children: [
          Material(
            color: colors.surfaceColor,
            borderRadius:
                BorderRadius.circular(AppConstants.borderRadiusMedium),
            child: InkWell(
              onTap:
                  widget.multiple ? () => setState(() => _open = !_open) : null,
              child: Padding(
                  padding: const EdgeInsets.only(
                      left: AppConstants.paddingMedium,
                      right: AppConstants.paddingXSmall),
                  child: Row(children: [
                    Expanded(
                        child: Text(title,
                            style: TextStyle(
                                color: colors.accentColor,
                                fontSize: AppConstants.fontSizeMedium,
                                fontWeight: AppConstants.fontWeightSemiBold))),
                    IconButton(
                        tooltip: 'Редактировать тренировку ${widget.index + 1}',
                        onPressed: widget.onEdit,
                        icon: Icon(Icons.edit_outlined,
                            color: colors.activityLabelColor, size: 18)),
                    if (widget.multiple)
                      Padding(
                          padding: const EdgeInsets.only(
                              right: AppConstants.paddingSmall),
                          child: Icon(
                              _open
                                  ? Icons.keyboard_arrow_down
                                  : Icons.chevron_right,
                              color: colors.textSecondaryColor,
                              size: 18)),
                  ])),
            ),
          ),
          if (!widget.multiple || _open)
            for (final entry in widget.workout.entries)
              ExpandableExerciseWidget(
                key: ValueKey(entry.workoutExerciseId!),
                exercise: entry.exercise!,
                sets: entry.loadedSets,
                expanded: _expanded.contains(entry.workoutExerciseId!),
                onToggle: () => setState(() {
                  final id = entry.workoutExerciseId!;
                  if (!_expanded.remove(id)) {
                    _expanded.add(id);
                  }
                }),
              ),
        ]));
  }
}
