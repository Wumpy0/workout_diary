import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../constants/app_constants.dart';
import '../models/app_models.dart';
import '../theme/app_colors.dart';
import '../widgets/workout_card.dart';
import '../widgets/stats_card.dart';
import '../widgets/quick_action_button.dart';

class HomeScreen extends StatelessWidget {
  final AppDatabase database;
  final int userId;

  const HomeScreen({
    super.key,
    required this.database,
    required this.userId,
  });

  // Получить данные для статистики
  List<StatsItem> _getStatsData() {
    return [
      const StatsItem(
        label: AppConstants.statsWorkouts,
        value: AppConstants.statWorkoutsValue,
        icon: Icons.fitness_center,
        color: AppColors.primaryIndigo,
      ),
      const StatsItem(
        label: AppConstants.statsCalories,
        value: AppConstants.statCaloriesValue,
        icon: Icons.local_fire_department,
        color: AppColors.dangerRed,
      ),
      const StatsItem(
        label: AppConstants.statsStreak,
        value: AppConstants.statStreakValue,
        icon: Icons.trending_up,
        color: AppColors.successGreen,
      ),
    ];
  }

  // Получить данные для тренировок
  List<WorkoutItem> _getWorkoutData(BuildContext context) {
    return [
      WorkoutItem(
        title: AppConstants.workoutCardio,
        duration: AppConstants.duration30,
        calories: AppConstants.calories250,
        icon: Icons.run_circle_outlined,
        onTap: () => _showMessage(context, AppConstants.messageCardioTap),
      ),
      WorkoutItem(
        title: AppConstants.workoutStrength,
        duration: AppConstants.duration45,
        calories: AppConstants.calories350,
        icon: Icons.health_and_safety_outlined,
        onTap: () => _showMessage(context, AppConstants.messageStrengthTap),
      ),
      WorkoutItem(
        title: AppConstants.workoutYoga,
        duration: AppConstants.duration20,
        calories: AppConstants.calories100,
        icon: Icons.self_improvement_outlined,
        onTap: () => _showMessage(context, AppConstants.messageYogaTap),
      ),
    ];
  }

  // Получить данные для быстрых действий
  List<QuickActionItem> _getQuickActionsData(BuildContext context) {
    return [
      QuickActionItem(
        label: AppConstants.actionNewWorkout,
        icon: Icons.add_circle_outline,
        backgroundColor: AppColors.primaryIndigo,
        onPressed: () => _showMessage(context, AppConstants.messageNewWorkout),
      ),
      QuickActionItem(
        label: AppConstants.actionHistory,
        icon: Icons.history,
        backgroundColor: AppColors.successGreen,
        onPressed: () => _showMessage(context, AppConstants.messageHistory),
      ),
      QuickActionItem(
        label: AppConstants.actionAchievements,
        icon: Icons.emoji_events_outlined,
        backgroundColor: AppColors.warningAmber,
        onPressed: () => _showMessage(context, AppConstants.messageAchievements),
      ),
      QuickActionItem(
        label: AppConstants.actionSettings,
        icon: Icons.settings_outlined,
        backgroundColor: Colors.blue,
        onPressed: () => _showMessage(context, AppConstants.messageSettings),
      ),
    ];
  }

  // Показать сообщение
  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stats = _getStatsData();
    final workouts = _getWorkoutData(context);
    final actions = _getQuickActionsData(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.paddingLarge,
            AppConstants.paddingXLarge,
            AppConstants.paddingLarge,
            AppConstants.paddingXXLarge,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGreeting(context),
              const SizedBox(height: AppConstants.paddingXXLarge),
              _buildStatsSection(context, stats),
              const SizedBox(height: AppConstants.paddingXXLarge),
              _buildWorkoutSection(context, workouts),
              const SizedBox(height: AppConstants.paddingXXLarge),
              _buildActionsSection(context, actions),
              const SizedBox(height: AppConstants.paddingLarge),
            ],
          ),
        ),
      ),
    );
  }

  // Построить приветствие
  Widget _buildGreeting(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppConstants.homeGreeting,
          style: Theme.of(context).textTheme.displayLarge,
        ),
        const SizedBox(height: AppConstants.paddingSmall),
        Text(
          AppConstants.homeStatsLabel,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  // Построить секцию статистики
  Widget _buildStatsSection(BuildContext context, List<StatsItem> stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          mainAxisSpacing: AppConstants.paddingMedium,
          crossAxisSpacing: AppConstants.paddingMedium,
          childAspectRatio: 0.85,
          physics: const NeverScrollableScrollPhysics(),
          children: stats
              .map((item) => StatsCard(
                    label: item.label,
                    value: item.value,
                    icon: item.icon,
                    color: item.color,
                  ))
              .toList(),
        ),
      ],
    );
  }

  // Построить секцию тренировок
  Widget _buildWorkoutSection(BuildContext context, List<WorkoutItem> workouts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppConstants.recentWorkouts,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppConstants.paddingMedium),
        ...workouts.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
            child: WorkoutCard(
              title: item.title,
              duration: item.duration,
              calories: item.calories,
              icon: item.icon,
              onTap: item.onTap,
            ),
          );
        }).toList(),
      ],
    );
  }

  // Построить секцию быстрых действий
  Widget _buildActionsSection(BuildContext context, List<QuickActionItem> actions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppConstants.quickActions,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppConstants.paddingMedium),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          mainAxisSpacing: AppConstants.paddingMedium,
          crossAxisSpacing: AppConstants.paddingMedium,
          childAspectRatio: 1.1,
          physics: const NeverScrollableScrollPhysics(),
          children: actions
              .map((item) => QuickActionButton(
                    label: item.label,
                    icon: item.icon,
                    backgroundColor: item.backgroundColor,
                    onPressed: item.onPressed,
                  ))
              .toList(),
        ),
      ],
    );
  }
}
