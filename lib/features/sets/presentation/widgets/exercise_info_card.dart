import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../../exercises/presentation/pages/muscle_images.dart';
import '../../domain/entities/set_entity.dart';

import 'set_history_widget.dart';

class ExerciseInfoCard extends StatelessWidget {
  final ExerciseEntity exercise;
  final List<SetEntity> sets;
  final int setIndex;

  const ExerciseInfoCard({
    super.key,
    required this.exercise,
    required this.sets,
    required this.setIndex,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final image = muscleImages[exercise.muscleGroup];
    final description = exercise.description?.trim() ?? '';
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: AppConstants.paddingLarge),
      decoration: BoxDecoration(
          color: colors.surfaceColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.borderColor)),
      child: Column(children: [
        Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(children: [
              if (image != null)
                Image.asset('assets/muscle_maps/$image.png',
                    width: 40, height: 45)
              else
                const Icon(Icons.fitness_center),
              const SizedBox(width: AppConstants.padding10),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(exercise.name,
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: AppConstants.fontWeightSemiBold)),
                    Text(exercise.muscleGroup,
                        style: TextStyle(
                            color: colors.textSecondaryColor,
                            fontSize: AppConstants.fontSize13)),
                  ])),
              Transform.translate(
                  offset:
                      description.isEmpty ? Offset.zero : const Offset(0, -4),
                  child: Column(children: [
                    if (description.isNotEmpty)
                      IconButton(
                        tooltip: 'Описание упражнения',
                        icon: Icon(Icons.info_outline,
                            size: AppConstants.iconSize20,
                            color: colors.accentColor),
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: colors.surfaceColor,
                            scrollable: true,
                            title: Text(exercise.name),
                            content: Text(description,
                                style:
                                    TextStyle(color: colors.textPrimaryColor)),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Закрыть'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                            color: colors.accentSurfaceColor,
                            border: Border.all(color: colors.accentBorderColor),
                            borderRadius: BorderRadius.circular(20)),
                        child: Text('${setIndex + 1}-й подход',
                            style: TextStyle(
                                color: colors.accentColor,
                                fontSize: AppConstants.fontSizeSmall,
                                fontWeight: AppConstants.fontWeightSemiBold))),
                  ])),
            ])),
        if (sets.isNotEmpty)
          SetHistoryWidget(
              sets: sets, previous: setIndex > 0 ? sets[setIndex - 1] : null),
      ]),
    );
  }
}
