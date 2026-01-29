import 'package:flutter/material.dart';

/// Модель для элемента статистики на главном экране
class StatsItem {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const StatsItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}

/// Модель для элемента тренировки в списке на главном экране
class WorkoutItem {
  final String title;
  final String duration;
  final String calories;
  final IconData icon;
  final VoidCallback? onTap;

  const WorkoutItem({
    required this.title,
    required this.duration,
    required this.calories,
    required this.icon,
    this.onTap,
  });
}

/// Модель для быстрого действия на главном экране
class QuickActionItem {
  final String label;
  final IconData icon;
  final Color? backgroundColor;
  final VoidCallback onPressed;

  const QuickActionItem({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.backgroundColor,
  });
}
