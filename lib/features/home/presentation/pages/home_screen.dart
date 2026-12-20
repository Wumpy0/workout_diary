import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/activity/workout_activity_widget.dart';
import '../widgets/strength/strength_index_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.themeColors.backgroundColor,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                  AppConstants.paddingXLarge,
                  AppConstants.paddingMedium,
                  AppConstants.paddingXLarge,
                  AppConstants.paddingXLarge),
              children: const [
                WorkoutActivityWidget(),
                SizedBox(height: AppConstants.paddingMedium),
                StrengthIndexWidget(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
