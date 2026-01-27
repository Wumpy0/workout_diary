import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';
import '../repositories/exercise_repository.dart';
import '../repositories/workout_repository.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import 'bottom_navigation_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late AppDatabase _database;
  late ExerciseRepository _exerciseRepo;
  late WorkoutRepository _workoutRepo;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _initializeApp();
    });
  }

  Future<void> _initializeApp() async {
    try {
      // Инициализация БД
      _database = AppDatabase();
      _exerciseRepo = ExerciseRepository(database: _database);
      _workoutRepo = WorkoutRepository(database: _database);

      // Инициализация упражнений только при первом запуске
      final prefs = await SharedPreferences.getInstance();
      final isDbInitialized = prefs.getBool('isDbInitialized') ?? false;
      if (!isDbInitialized) {
        await _exerciseRepo.initializeDefaultExercises();
        await prefs.setBool('isDbInitialized', true);
      }

      // Проверяем наличие активной тренировки
      const userId = 1;
      final hasOngoing = await _workoutRepo.hasOngoingWorkout(userId);

      if (!mounted) return;

      _navigateToNextScreen(hasOngoing, userId);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }

  void _navigateToNextScreen(bool hasOngoing, int userId) {
    if (!mounted) return;

    // Всегда открываем BottomNavigationScreen
    // Если есть активная тренировка, открываем с индексом 1 (AddWorkoutScreen)
    // Иначе открываем с индексом 0 (HomeScreen)
    final initialIndex = hasOngoing ? 1 : 0;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => BottomNavigationScreen(
          database: _database,
          userId: userId,
          initialIndex: initialIndex,
        ),
        maintainState: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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