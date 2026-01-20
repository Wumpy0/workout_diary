import 'package:flutter/material.dart';
import 'base_screen.dart';

class AddWorkoutScreen extends StatelessWidget {
  const AddWorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const BaseScreen(
      title: 'Добавить тренировку',
      icon: Icons.add_circle_outline,
      message: 'Создавайте новые тренировки и отслеживайте прогресс\nВсе ваши данные сохраняются автоматически',
    );
  }
}