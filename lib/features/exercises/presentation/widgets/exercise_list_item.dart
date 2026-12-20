import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/exercise_entity.dart';
import '../pages/muscle_images.dart';

class ExerciseListItem extends StatelessWidget {
  const ExerciseListItem(
      {super.key,
      required this.exercise,
      required this.subtitle,
      required this.onTap,
      this.expanded});
  final ExerciseEntity exercise;
  final String subtitle;
  final VoidCallback onTap;
  final bool? expanded;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final compact = expanded != null;
    final image = muscleImages[exercise.muscleGroup];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: 75,
      horizontalTitleGap: compact ? 23 : 14,
      leading: SizedBox(
          width: compact ? 42 : 64,
          height: compact ? 45 : 55,
          child: Center(
            child: image == null
                ? Icon(Icons.fitness_center, color: colors.accentColor)
                : Image.asset('assets/muscle_maps/$image.png',
                    width: compact ? 40 : 50,
                    height: compact ? 45 : 55,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true),
          )),
      title: Text(exercise.name,
          style: TextStyle(
              color: colors.textPrimaryColor,
              fontSize: AppConstants.fontSizeBase,
              fontWeight: AppConstants.fontWeightSemiBold)),
      subtitle: Text(subtitle,
          style: TextStyle(
              color: colors.textSecondaryColor,
              fontSize: AppConstants.fontSize13)),
      trailing: compact
          ? AnimatedRotation(
              turns: expanded! ? .25 : 0,
              duration: AppConstants.durationFast,
              child: Icon(Icons.chevron_right,
                  size: 18, color: colors.textSecondaryColor))
          : null,
      onTap: onTap,
    );
  }
}
