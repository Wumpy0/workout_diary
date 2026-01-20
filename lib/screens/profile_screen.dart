import 'package:flutter/material.dart';
import 'base_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const BaseScreen(
      title: 'Профиль',
      icon: Icons.person_outline,
      message: 'Управляйте своим профилем\nПросматривайте статистику и достижения',
    );
  }
}