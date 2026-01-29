import 'package:flutter/material.dart';

/// Модель для элемента навигации
class NavItem {
  final IconData icon;
  final String label;

  const NavItem({
    required this.icon,
    required this.label,
  });
}
