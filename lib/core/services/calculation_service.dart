/// Сервис для расчётов и вычисления метрик тренировок
/// 
/// Используется use cases для:
/// - Расчёта объёма (вес * повторения)
/// - Расчёта средней интенсивности
/// - Расчёта усталости
class CalculationService {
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
