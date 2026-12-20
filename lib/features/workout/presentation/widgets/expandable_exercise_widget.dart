import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../../exercises/presentation/widgets/exercise_list_item.dart';
import '../../../sets/domain/entities/set_entity.dart';
import 'workout_set_row.dart';

class ExpandableExerciseWidget extends StatelessWidget {
  const ExpandableExerciseWidget(
      {super.key,
      required this.exercise,
      required this.sets,
      required this.expanded,
      required this.onToggle,
      required this.onAddSet,
      required this.onEditSet,
      required this.onDeleteSet});
  final ExerciseEntity exercise;
  final List<SetEntity> sets;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onAddSet;
  final ValueChanged<SetEntity> onEditSet;
  final ValueChanged<SetEntity> onDeleteSet;

  String get _subtitle {
    final count = sets.length;
    final suffix = switch (count % 100) {
      >= 11 && <= 14 => 'подходов',
      _ => switch (count % 10) {
          1 => 'подход',
          2 || 3 || 4 => 'подхода',
          _ => 'подходов'
        },
    };
    return '$count $suffix';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    return Column(children: [
      ExerciseListItem(
        exercise: exercise,
        subtitle: _subtitle,
        expanded: expanded,
        onTap: onToggle,
      ),
      AnimatedSize(
        duration: AppConstants.durationFast,
        alignment: Alignment.topCenter,
        child: !expanded
            ? const SizedBox(width: double.infinity)
            : Container(
                margin: const EdgeInsets.only(bottom: AppConstants.padding10),
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 3),
                decoration: BoxDecoration(
                    color: colors.contrastBackgroundColor,
                    borderRadius:
                        BorderRadius.circular(AppConstants.borderRadiusMedium)),
                child: Material(
                    type: MaterialType.transparency,
                    child: Column(children: [
                      for (final set in sets)
                        WorkoutSetRow(
                            key: ValueKey(set.setId),
                            set: set,
                            onEdit: () => onEditSet(set),
                            onDelete: () => onDeleteSet(set)),
                      SizedBox(
                          width: double.infinity,
                          child: TextButton.icon(
                            onPressed: onAddSet,
                            style: TextButton.styleFrom(
                                foregroundColor: colors.accentColor),
                            icon: CircleAvatar(
                                radius: 11,
                                backgroundColor: colors.accentSurfaceColor,
                                child: Icon(Icons.add,
                                    size: 14, color: colors.accentColor)),
                            label: const Text('Добавить подход',
                                style: TextStyle(
                                    fontSize: AppConstants.fontSize13,
                                    fontWeight:
                                        AppConstants.fontWeightSemiBold)),
                          )),
                    ])),
              ),
      ),
    ]);
  }
}
