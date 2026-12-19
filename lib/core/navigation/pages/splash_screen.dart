import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/app_constants.dart';
import '../../theme/app_colors.dart';
import '../../../features/home/presentation/providers/home_providers.dart';
import 'bottom_navigation_screen.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasOngoingAsync = ref.watch(hasOngoingWorkoutProvider);

    return hasOngoingAsync.when(
      loading: () => _buildLoadingScreen(context),
      error: (err, stack) => _buildErrorScreen(context, err.toString()),
      data: (hasOngoing) {
        Future.microtask(() {
          if (!context.mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => BottomNavigationScreen(
                initialIndex: hasOngoing ? 1 : 0,
              ),
            ),
          );
        });

        return _buildLoadingScreen(context);
      },
    );
  }

  Widget _buildLoadingScreen(BuildContext context) {
    return Scaffold(
      backgroundColor: context.themeColors.accentColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLogo(context),
            const SizedBox(height: 40),
            _buildTitle(context),
            const SizedBox(height: 12),
            _buildSubtitle(context),
            const SizedBox(height: 60),
            _buildLoadingIndicator(context),
            const SizedBox(height: 40),
            _buildLoadingText(context),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen(BuildContext context, String error) {
    return Scaffold(
      backgroundColor: context.themeColors.accentColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: AppConstants.iconSizeXLarge,
              color: context.themeColors.onAccentColor,
            ),
            const SizedBox(height: 24),
            Text(
              'Ошибка инициализации',
              style: TextStyle(
                fontSize: AppConstants.fontSizeLarge,
                fontWeight: FontWeight.bold,
                color: context.themeColors.onAccentColor,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                error,
                style: TextStyle(
                  fontSize: AppConstants.fontSizeMedium,
                  color: context.themeColors.onAccentColor.withAlpha(179),
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.themeColors.onAccentColor
            .withValues(alpha: AppConstants.opacityMedium),
      ),
      child: Icon(
        Icons.fitness_center,
        size: AppConstants.iconSizeXXXLarge,
        color: context.themeColors.onAccentColor,
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Text(
      'Workout Diary',
      style: TextStyle(
        fontSize: AppConstants.fontSizeTitle,
        fontWeight: FontWeight.w900,
        color: context.themeColors.onAccentColor,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildSubtitle(BuildContext context) {
    return Text(
      'Ваш спортивный дневник',
      style: TextStyle(
        fontSize: AppConstants.fontSizeBase,
        fontWeight: AppConstants.fontWeightNormal,
        color: context.themeColors.onAccentColor.withAlpha(179),
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildLoadingIndicator(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingLarge),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.themeColors.onAccentColor
            .withValues(alpha: AppConstants.opacityLight),
      ),
      child: CircularProgressIndicator(
        valueColor:
            AlwaysStoppedAnimation<Color>(context.themeColors.onAccentColor),
        strokeWidth: 3,
      ),
    );
  }

  Widget _buildLoadingText(BuildContext context) {
    return Text(
      'Загрузка...',
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: context.themeColors.onAccentColor.withAlpha(179),
      ),
    );
  }
}
