/// Сервис для расчётов и вычисления метрик тренировок
/// 
/// Используется use cases для:
/// - Расчёта объёма (вес * повторения)
/// - Расчёта средней интенсивности
/// - Расчёта усталости
class CalculationService {
  // ══════════════════════════════════════════════════════════════════
  // VOLUME CALCULATIONS
  // ══════════════════════════════════════════════════════════════════

  /// Рассчитать объём одного подхода (вес * повторения)
  static double calculateSetVolume(double weight, int reps) {
    return weight * reps;
  }

  /// Рассчитать общий объём упражнения (сумма всех подходов)
  static double calculateExerciseVolume(List<({double weight, int reps})> sets) {
    double totalVolume = 0;
    for (final set in sets) {
      totalVolume += calculateSetVolume(set.weight, set.reps);
    }
    return totalVolume;
  }

  // ══════════════════════════════════════════════════════════════════
  // INTENSITY CALCULATIONS
  // ══════════════════════════════════════════════════════════════════

  /// Рассчитать среднюю интенсивность (вес / макс. вес * 100)
  static double calculateIntensity({
    required double weight,
    required double maxWeight,
  }) {
    if (maxWeight <= 0) return 0;
    return (weight / maxWeight) * 100;
  }

  /// Рассчитать среднюю интенсивность тренировки
  static double calculateAverageIntensity(List<double> intensities) {
    if (intensities.isEmpty) return 0;
    final sum = intensities.fold<double>(0, (a, b) => a + b);
    return sum / intensities.length;
  }

  // ══════════════════════════════════════════════════════════════════
  // FATIGUE CALCULATIONS
  // ══════════════════════════════════════════════════════════════════

  /// Рассчитать уровень усталости в подходе (от 1 до 10)
  /// 
  /// Формула основана на:
  /// - Количество повторений (больше повторений = больше усталости)
  /// - Вес (тяжелее = больше усталости)
  /// - RPE (воспринимаемая сложность)
  static double calculateSetFatigue({
    required int reps,
    required double weight,
    int rpe = 7, // Rate of Perceived Exertion (1-10)
  }) {
    // Базовая формула: (повторения * 0.5) + (вес * 0.01) + (RPE * 0.3)
    final fatigue = (reps * 0.5) + (weight * 0.01) + (rpe * 0.3);
    
    // Ограничиваем значение от 1 до 10
    return fatigue.clamp(1.0, 10.0);
  }

  /// Рассчитать среднюю усталость тренировки
  static double calculateAverageFatigue(List<double> fatigues) {
    if (fatigues.isEmpty) return 0;
    final sum = fatigues.fold<double>(0, (a, b) => a + b);
    return sum / fatigues.length;
  }

  // ══════════════════════════════════════════════════════════════════
  // HEART RATE CALCULATIONS
  // ══════════════════════════════════════════════════════════════════

  /// Рассчитать среднее сердцебиение
  static int calculateAverageHeartRate(List<int> heartRates) {
    if (heartRates.isEmpty) return 0;
    final sum = heartRates.fold<int>(0, (a, b) => a + b);
    return (sum / heartRates.length).round();
  }

  /// Рассчитать максимальное сердцебиение (220 - возраст)
  static int calculateMaxHeartRate(int age) {
    return 220 - age;
  }

  // ══════════════════════════════════════════════════════════════════
  // ONE REP MAX (ORM) CALCULATIONS
  // ══════════════════════════════════════════════════════════════════

  /// Рассчитать предполагаемый 1RM (один подход на максимум)
  /// 
  /// Используется формула Епли (Epley):
  /// 1RM = вес * (1 + повторения / 30)
  static double calculateEstimated1RM({
    required double weight,
    required int reps,
  }) {
    if (reps == 1) return weight; // Если это уже 1RM
    return weight * (1 + (reps / 30));
  }

  // ══════════════════════════════════════════════════════════════════
  // PROGRESS CALCULATIONS
  // ══════════════════════════════════════════════════════════════════

  /// Рассчитать процент прогресса
  static double calculateProgressPercent({
    required double initial,
    required double current,
  }) {
    if (initial == 0) return 0;
    return ((current - initial) / initial) * 100;
  }

  /// Рассчитать разницу между двумя значениями
  static double calculateDifference(double value1, double value2) {
    return (value2 - value1).abs();
  }

  // ══════════════════════════════════════════════════════════════════
  // STREAK CALCULATIONS
  // ══════════════════════════════════════════════════════════════════

  /// Рассчитать текущую серию тренировок (в днях)
  static int calculateStreak(List<DateTime> workoutDates) {
    if (workoutDates.isEmpty) return 0;

    // Сортируем даты в обратном порядке (самые свежие сверху)
    final sortedDates = workoutDates.toList()..sort((a, b) => b.compareTo(a));

    int streak = 0;
    DateTime? lastDate;

    for (final date in sortedDates) {
      if (lastDate == null) {
        // Первая дата - проверяем что она сегодня или вчера
        final today = DateTime.now();
        final yesterday = today.subtract(const Duration(days: 1));

        if (_isSameDay(date, today) || _isSameDay(date, yesterday)) {
          streak = 1;
          lastDate = date;
        } else {
          break;
        }
      } else {
        // Проверяем что дата на один день раньше последней
        final expectedDate = lastDate.subtract(const Duration(days: 1));

        if (_isSameDay(date, expectedDate)) {
          streak++;
          lastDate = date;
        } else {
          break;
        }
      }
    }

    return streak;
  }

  // ══════════════════════════════════════════════════════════════════
  // PRIVATE HELPERS
  // ══════════════════════════════════════════════════════════════════

  static bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
