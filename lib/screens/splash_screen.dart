import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_constants.dart';
import '../providers/providers.dart';
import '../theme/app_colors.dart';
import 'bottom_navigation_screen.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Инициализируем приложение
    final initAsync = ref.watch(appInitializationProvider);
    // Проверяем наличие активной тренировки
    final hasOngoingAsync = ref.watch(hasOngoingWorkoutProvider);

    return initAsync.when(
      loading: () => _buildLoadingScreen(),
      error: (err, stack) => _buildErrorScreen(err.toString()),
      data: (_) {
        // Инициализация завершена, проверяем активную тренировку
        return hasOngoingAsync.when(
          loading: () => _buildLoadingScreen(),
          error: (err, stack) => _buildErrorScreen(err.toString()),
          data: (hasOngoing) {
            // Навигация на основе наличия активной тренировки
            Future.microtask(() {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => BottomNavigationScreen(
                    initialIndex: hasOngoing ? 1 : 0,
                  ),
                  maintainState: false,
                ),
              );
            });

            return _buildLoadingScreen();
          },
        );
      },
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor: AppColors.primaryIndigo,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLogo(),
            const SizedBox(height: 40),
            _buildTitle(),
            const SizedBox(height: 12),
            _buildSubtitle(),
            const SizedBox(height: 60),
            _buildLoadingIndicator(),
            const SizedBox(height: 40),
            _buildLoadingText(),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen(String error) {
    return Scaffold(
      backgroundColor: AppColors.primaryIndigo,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: AppConstants.iconSizeXLarge,
              color: Colors.white,
            ),
            const SizedBox(height: 24),
            const Text(
              'Ошибка инициализации',
              style: TextStyle(
                fontSize: AppConstants.fontSizeLarge,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                error,
                style: const TextStyle(
                  fontSize: AppConstants.fontSizeMedium,
                  color: Colors.white70,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(AppConstants.opacityMedium),
      ),
      child: const Icon(
        Icons.fitness_center,
        size: AppConstants.iconSizeXXXLarge,
        color: Colors.white,
      ),
    );
  }

  Widget _buildTitle() {
    return const Text(
      'Workout Diary',
      style: TextStyle(
        fontSize: AppConstants.fontSizeTitle,
        fontWeight: FontWeight.w900,
        color: Colors.white,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildSubtitle() {
    return const Text(
      'Ваш спортивный дневник',
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: Colors.white70,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingLarge),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(AppConstants.opacityLight),
      ),
      child: const CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        strokeWidth: 3,
      ),
    );
  }

  Widget _buildLoadingText() {
    return const Text(
      'Загрузка...',
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Colors.white70,
      ),
    );
  }
}