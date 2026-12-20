/// Дни активности хранятся по местной дате начала тренировки.
class WorkoutActivityEntity {
  static const weekCount = 12;
  final DateTime today;
  final Set<DateTime> trainingDays;
  final int streakWeeks;

  const WorkoutActivityEntity._(
      this.today, this.trainingDays, this.streakWeeks);

  DateTime get startDate => DateTime(today.year, today.month,
      today.day - today.weekday + 1 - (weekCount - 1) * 7);

  factory WorkoutActivityEntity.fromDates(
      Iterable<DateTime> dates, DateTime now) {
    final today = _day(now);
    final days = <DateTime>{};
    final weeks = <DateTime>{};
    for (final date in dates) {
      final day = _day(date);
      if (day.isAfter(today)) continue;
      days.add(day);
      weeks.add(_monday(day));
    }

    // Незавершённая неделя без тренировок ещё не прерывает серию.
    var week = _monday(today);
    if (!weeks.contains(week)) week = _previousWeek(week);
    var streak = 0;
    while (weeks.contains(week)) {
      streak++;
      week = _previousWeek(week);
    }
    return WorkoutActivityEntity._(today, Set.unmodifiable(days), streak);
  }

  static DateTime _day(DateTime date) {
    final local = date.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  static DateTime _monday(DateTime date) =>
      DateTime(date.year, date.month, date.day - date.weekday + 1);

  static DateTime _previousWeek(DateTime monday) =>
      DateTime(monday.year, monday.month, monday.day - 7);
}
