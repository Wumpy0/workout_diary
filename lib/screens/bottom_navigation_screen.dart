import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../models/app_models.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'add_workout_screen.dart';

class BottomNavigationScreen extends StatefulWidget {
  final AppDatabase database;
  final int userId;
  final int initialIndex;

  const BottomNavigationScreen({
    super.key,
    required this.database,
    required this.userId,
    this.initialIndex = 0,
  });

  @override
  State<BottomNavigationScreen> createState() => _BottomNavigationScreenState();
}

class _BottomNavigationScreenState extends State<BottomNavigationScreen> {
  late int _selectedIndex;

  // Конфигурация навигации
  static const List<NavItem> _navItems = [
    NavItem(icon: Icons.home, label: 'Home'),
    NavItem(icon: Icons.add, label: 'Add'),
    NavItem(icon: Icons.person, label: 'Profile'),
  ];

  // Список экранов (получаем через метод для передачи параметров)
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _screens = <Widget>[
      HomeScreen(
        database: widget.database,
        userId: widget.userId,
      ),
      AddWorkoutScreen(
        database: widget.database,
        userId: widget.userId,
      ),
      ProfileScreen(
        database: widget.database,
        userId: widget.userId,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        iconSize: 32,
        items: _navItems
            .map((item) => BottomNavigationBarItem(
                  icon: Icon(item.icon),
                  label: item.label,
                ))
            .toList(),
        onTap: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}