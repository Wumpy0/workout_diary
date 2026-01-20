import 'package:flutter/material.dart';
import 'base_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const BaseScreen(
      title: 'Главная',
      icon: Icons.home_outlined,
      message: 'Добро пожаловать на главную страницу!\nЗдесь вы сможете видеть статистику ваших тренировок',
    );
  }
}