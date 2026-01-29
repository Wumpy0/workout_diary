import 'package:intl/intl.dart';

/// Сервис для форматирования данных приложения
/// 
/// Централизованное место для всех операций форматирования.
class FormattingService {
  // ══════════════════════════════════════════════════════════════════
  // DATE FORMATTING
  // ══════════════════════════════════════════════════════════════════

  /// Форматировать дату в локализованный формат (дд.мм.гггг)
  static String formatDate(DateTime date) {
    return DateFormat('dd.MM.yyyy', 'ru_RU').format(date);
  }

  /// Форматировать дату и время (дд.мм.гггг чч:мм)
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('dd.MM.yyyy HH:mm', 'ru_RU').format(dateTime);
  }

  /// Форматировать только время (чч:мм)
  static String formatTime(DateTime dateTime) {
    return DateFormat('HH:mm', 'ru_RU').format(dateTime);
  }

  /// Форматировать время в разговорном формате (вчера, сегодня, завтра)
  static String formatDateAsRelative(DateTime date) {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));

    if (_isSameDay(date, today)) {
      return 'Сегодня';
    } else if (_isSameDay(date, yesterday)) {
      return 'Вчера';
    } else if (_isSameDay(date, tomorrow)) {
      return 'Завтра';
    } else {
      return formatDate(date);
    }
  }

  // ══════════════════════════════════════════════════════════════════
  // DURATION FORMATTING
  // ══════════════════════════════════════════════════════════════════

  /// Форматировать продолжительность в формат ч:мм:сс
  static String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  /// Форматировать продолжительность в человеческом формате (2ч 30м)
  static String formatDurationHuman(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    if (hours > 0) {
      return '${hours}ч ${minutes}м';
    } else {
      return '${minutes}м';
    }
  }

  // ══════════════════════════════════════════════════════════════════
  // NUMBER FORMATTING
  // ══════════════════════════════════════════════════════════════════

  /// Форматировать число как вес (с одной десятичной)
  static String formatWeight(double weight) {
    return weight.toStringAsFixed(1);
  }

  /// Форматировать число как процент
  static String formatPercent(double percent) {
    return '${percent.toStringAsFixed(1)}%';
  }

  /// Форматировать число в локализованный формат (с разделителями)
  static String formatNumber(num value) {
    final formatter = NumberFormat('#,##0.##', 'ru_RU');
    return formatter.format(value);
  }

  /// Форматировать число как калории
  static String formatCalories(double calories) {
    return '${formatNumber(calories)} ккал';
  }

  // ══════════════════════════════════════════════════════════════════
  // STRING FORMATTING
  // ══════════════════════════════════════════════════════════════════

  /// Капитализировать первую букву строки
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  /// Сделать первую букву строки прописной (для всего текста)
  static String capitalizeAll(String text) {
    return text.split(' ').map(capitalize).join(' ');
  }

  /// Обрезать текст до заданной длины с многоточием
  static String truncate(String text, {int maxLength = 30}) {
    if (text.length <= maxLength) return text;
    return text.substring(0, maxLength - 3) + '...';
  }

  // ══════════════════════════════════════════════════════════════════
  // PRIVATE HELPERS
  // ══════════════════════════════════════════════════════════════════

  /// Проверить являются ли две даты одним днём
  static bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
