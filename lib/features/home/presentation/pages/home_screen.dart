import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/activity/workout_activity_widget.dart';
import '../widgets/charts/workout_intensity_widget.dart';
import '../widgets/charts/workout_volume_widget.dart';
import '../widgets/charts/strength_index_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const sections = [
      WorkoutActivityWidget(),
      StrengthIndexWidget(),
      WorkoutVolumeWidget(),
      WorkoutIntensityWidget(),
    ];
    return Scaffold(
      backgroundColor: context.themeColors.backgroundColor,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                  AppConstants.paddingXLarge,
                  AppConstants.paddingMedium,
                  AppConstants.paddingXLarge,
                  AppConstants.paddingXLarge),
              itemCount: sections.length,
              itemBuilder: (context, index) => sections[index],
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppConstants.paddingMedium),
            ),
          ),
        ),
      ),
    );
  }
}
