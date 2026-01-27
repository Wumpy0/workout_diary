/// Константы приложения
/// 
/// Централизованное хранилище всех магических чисел и строк для обеспечения
/// единообразного стиля и легкости изменений дизайна по всему приложению.
class AppConstants {
  // ──────────────────────────────────────────────────────────────────
  // SPACING & PADDING
  // ──────────────────────────────────────────────────────────────────
  
  static const double paddingXSmall = 4;
  static const double paddingSmall = 8;
  static const double paddingMedium = 12;
  static const double paddingLarge = 16;
  static const double paddingXLarge = 24;
  static const double paddingXXLarge = 32;

  // ──────────────────────────────────────────────────────────────────
  // BORDER RADIUS
  // ──────────────────────────────────────────────────────────────────
  
  static const double borderRadiusSmall = 8;
  static const double borderRadiusMedium = 12;
  static const double borderRadiusLarge = 16;

  // ──────────────────────────────────────────────────────────────────
  // ICON SIZES
  // ──────────────────────────────────────────────────────────────────
  
  static const double iconSizeSmall = 16;
  static const double iconSizeMedium = 24;
  static const double iconSizeLarge = 32;
  static const double iconSizeXLarge = 48;
  static const double iconSizeXXLarge = 64;
  static const double iconSizeXXXLarge = 80;

  // ──────────────────────────────────────────────────────────────────
  // ANIMATION & DURATION
  // ──────────────────────────────────────────────────────────────────
  
  static const Duration durationFast = Duration(milliseconds: 200);
  static const Duration durationNormal = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 500);

  // ──────────────────────────────────────────────────────────────────
  // ELEVATION & SHADOWS
  // ──────────────────────────────────────────────────────────────────
  
  static const double elevationNone = 0;
  static const double elevationSmall = 2;
  static const double elevationMedium = 4;
  static const double elevationLarge = 8;

  // ──────────────────────────────────────────────────────────────────
  // OPACITY
  // ──────────────────────────────────────────────────────────────────
  
  static const double opacityLight = 0.1;
  static const double opacityMedium = 0.15;
  static const double opacityStrong = 0.25;
  static const double opacityDisabled = 0.5;

  // ──────────────────────────────────────────────────────────────────
  // FONT SIZES (для future use)
  // ──────────────────────────────────────────────────────────────────
  
  static const double fontSizeSmall = 12;
  static const double fontSizeMedium = 14;
  static const double fontSizeBase = 16;
  static const double fontSizeLarge = 18;
  static const double fontSizeXLarge = 24;
  static const double fontSizeXXLarge = 32;
  static const double fontSizeTitle = 44;

  // ──────────────────────────────────────────────────────────────────
  // STRINGS - Home Screen
  // ──────────────────────────────────────────────────────────────────
  
  static const String homeGreeting = 'Добро пожаловать!';
  static const String homeStatsLabel = 'Вот ваша статистика за сегодня';
  static const String statsWorkouts = 'Тренировки';
  static const String statsCalories = 'Калории';
  static const String statsStreak = 'Серия';
  static const String recentWorkouts = 'Последние тренировки';
  static const String quickActions = 'Быстрые действия';

  // ──────────────────────────────────────────────────────────────────
  // STRINGS - Workout Data
  // ──────────────────────────────────────────────────────────────────
  
  static const String workoutCardio = 'Кардио';
  static const String workoutStrength = 'Силовая тренировка';
  static const String workoutYoga = 'Йога';
  static const String duration30 = '30 мин';
  static const String duration45 = '45 мин';
  static const String duration20 = '20 мин';
  static const String calories250 = '250';
  static const String calories350 = '350';
  static const String calories100 = '100';

  // ──────────────────────────────────────────────────────────────────
  // STRINGS - Quick Actions
  // ──────────────────────────────────────────────────────────────────
  
  static const String actionNewWorkout = 'Новая тренировка';
  static const String actionHistory = 'История';
  static const String actionAchievements = 'Достижения';
  static const String actionSettings = 'Настройки';

  // ──────────────────────────────────────────────────────────────────
  // STRINGS - Stats Values
  // ──────────────────────────────────────────────────────────────────
  
  static const String statWorkoutsValue = '5';
  static const String statCaloriesValue = '450';
  static const String statStreakValue = '12';

  // ──────────────────────────────────────────────────────────────────
  // STRINGS - Messages
  // ──────────────────────────────────────────────────────────────────
  
  static const String messageCardioTap = 'Нажата карточка: Кардио';
  static const String messageStrengthTap = 'Нажата карточка: Силовая';
  static const String messageYogaTap = 'Нажата карточка: Йога';
  static const String messageNewWorkout = 'Новая тренировка';
  static const String messageHistory = 'История тренировок';
  static const String messageAchievements = 'Мои достижения';
  static const String messageSettings = 'Настройки';
}
