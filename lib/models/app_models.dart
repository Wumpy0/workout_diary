import 'package:flutter/material.dart';

/// Модель для карточки статистики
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

/// Модель для карточки тренировки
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

/// Модель для быстрого действия
class QuickActionItem {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color backgroundColor;

  const QuickActionItem({
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.backgroundColor,
  });
}

/// Модель для пункта навигации
class NavItem {
  final IconData icon;
  final String label;

  const NavItem({
    required this.icon,
    required this.label,
  });
}

