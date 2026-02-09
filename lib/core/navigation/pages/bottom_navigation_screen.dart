import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/app_constants.dart';
import '../models/nav_models.dart';
import '../../../features/home/presentation/pages/home_screen.dart';
import '../../../features/profile/presentation/pages/profile_screen.dart';
import '../../../features/workout/presentation/pages/add_workout_screen.dart';

class BottomNavigationScreen extends ConsumerStatefulWidget {
  final int initialIndex;

  const BottomNavigationScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  ConsumerState<BottomNavigationScreen> createState() =>
      _BottomNavigationScreenState();
}

class _BottomNavigationScreenState
    extends ConsumerState<BottomNavigationScreen> {
  late int _selectedIndex;

  static const List<NavItem> _navItems = [
    NavItem(icon: Icons.home, label: 'Home'),
    NavItem(icon: Icons.add, label: 'Add'),
    NavItem(icon: Icons.person, label: 'Profile'),
  ];

  /// Кэшированные BottomNavigationBarItem чтобы избежать пересоздания при каждом ребилде
  static late final List<BottomNavigationBarItem> _navBarItems;
  static bool _navBarItemsInitialized = false;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _screens = <Widget>[
      const HomeScreen(),
      const AddWorkoutScreen(),
      const ProfileScreen(),
    ];
    
    // Инициализируем навбар айтемы один раз
    if (!_navBarItemsInitialized) {
      _navBarItems = _navItems
          .map((item) => BottomNavigationBarItem(
                icon: Icon(item.icon),
                label: item.label,
              ))
          .toList();
      _navBarItemsInitialized = true;
    }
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
        iconSize: AppConstants.iconSizeLarge,
        items: _navBarItems,
        onTap: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}
